[CmdletBinding()]
param(
    [switch]$Apply,
    [string]$RepositoryRoot,
    [string]$OverridesPath
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$ItemCount = 8192
$RecordSize = 84
$NameSize = 50
$ChecksumKey = [uint16]0xE2F1
$BuxCode = [byte[]](0xFC, 0xCF, 0xAB)
$StrictUtf8 = [System.Text.UTF8Encoding]::new($false, $true)

function Get-NormalizedPath {
    param([Parameter(Mandatory = $true)][string]$Path)

    return [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
}

function Assert-PathInsideRoot {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Root
    )

    $normalizedPath = Get-NormalizedPath -Path $Path
    $normalizedRoot = Get-NormalizedPath -Path $Root
    if (-not $normalizedPath.StartsWith($normalizedRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Path '$normalizedPath' is outside repository '$normalizedRoot'."
    }

    return $normalizedPath
}

function Convert-HexToBytes {
    param([Parameter(Mandatory = $true)][string]$Hex)

    if ($Hex.Length % 2 -ne 0 -or $Hex -notmatch '^[0-9A-Fa-f]+$') {
        throw "Invalid hexadecimal byte sequence '$Hex'."
    }

    $result = [byte[]]::new($Hex.Length / 2)
    for ($i = 0; $i -lt $result.Length; $i++) {
        $result[$i] = [Convert]::ToByte($Hex.Substring($i * 2, 2), 16)
    }

    return ,$result
}

function Get-Checksum {
    param(
        [Parameter(Mandatory = $true)][byte[]]$Buffer,
        [Parameter(Mandatory = $true)][int]$Length,
        [Parameter(Mandatory = $true)][uint16]$Key
    )

    [uint32]$result = [uint32](([uint32]$Key) -shl 9)
    for ($offset = 0; $offset -le $Length - 4; $offset += 4) {
        [uint32]$value = [BitConverter]::ToUInt32($Buffer, $offset)
        if (((($offset / 4) + $Key) % 2) -eq 0) {
            $result = [uint32]($result -bxor $value)
        }
        else {
            $result = [uint32](([uint64]$result + [uint64]$value) -band [uint64]4294967295)
        }

        if (($offset % 16) -eq 0) {
            $shift = (($offset / 4) % 8) + 1
            [uint32]$sum = [uint32](([uint64]$Key + [uint64]$result) -band [uint64]4294967295)
            $result = [uint32]($result -bxor ($sum -shr $shift))
        }
    }

    return $result
}

function Get-PlainRecord {
    param(
        [Parameter(Mandatory = $true)][byte[]]$Buffer,
        [Parameter(Mandatory = $true)][int]$Index
    )

    $record = [byte[]]::new($RecordSize)
    $offset = $Index * $RecordSize
    for ($i = 0; $i -lt $RecordSize; $i++) {
        $record[$i] = $Buffer[$offset + $i] -bxor $BuxCode[$i % $BuxCode.Length]
    }

    return ,$record
}

function Set-PlainRecord {
    param(
        [Parameter(Mandatory = $true)][byte[]]$Buffer,
        [Parameter(Mandatory = $true)][int]$Index,
        [Parameter(Mandatory = $true)][byte[]]$Record
    )

    $offset = $Index * $RecordSize
    for ($i = 0; $i -lt $RecordSize; $i++) {
        $Buffer[$offset + $i] = $Record[$i] -bxor $BuxCode[$i % $BuxCode.Length]
    }
}

function Get-NameBytes {
    param([Parameter(Mandatory = $true)][byte[]]$Record)

    $length = 0
    while ($length -lt $NameSize -and $Record[$length] -ne 0) {
        $length++
    }

    $result = [byte[]]::new($length)
    if ($length -gt 0) {
        [Array]::Copy($Record, 0, $result, 0, $length)
    }

    return ,$result
}

function Test-ByteSequenceEqual {
    param(
        [Parameter(Mandatory = $true)][byte[]]$Left,
        [Parameter(Mandatory = $true)][byte[]]$Right
    )

    if ($Left.Length -ne $Right.Length) {
        return $false
    }

    for ($i = 0; $i -lt $Left.Length; $i++) {
        if ($Left[$i] -ne $Right[$i]) {
            return $false
        }
    }

    return $true
}

if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
    $RepositoryRoot = Join-Path $PSScriptRoot '..\..'
}
$repo = Get-NormalizedPath -Path $RepositoryRoot

if ([string]::IsNullOrWhiteSpace($OverridesPath)) {
    $OverridesPath = Join-Path $PSScriptRoot 'canonical-english-overrides.json'
}
$overridesFile = Assert-PathInsideRoot -Path $OverridesPath -Root $repo
$configuration = Get-Content -LiteralPath $overridesFile -Raw | ConvertFrom-Json

if ($configuration.schemaVersion -ne 1) {
    throw "Unsupported schema version '$($configuration.schemaVersion)'."
}

$catalogPath = Assert-PathInsideRoot -Path (Join-Path $repo $configuration.catalog) -Root $repo
$bytes = [System.IO.File]::ReadAllBytes($catalogPath)
$dataLength = $ItemCount * $RecordSize
if ($bytes.Length -ne $dataLength + 4) {
    throw "Unexpected item catalog size '$($bytes.Length)'; expected '$($dataLength + 4)'."
}

$storedChecksum = [BitConverter]::ToUInt32($bytes, $dataLength)
$actualChecksum = Get-Checksum -Buffer $bytes -Length $dataLength -Key $ChecksumKey
if ($storedChecksum -ne $actualChecksum) {
    throw "Item catalog checksum mismatch before update: stored=$storedChecksum actual=$actualChecksum."
}

$seen = [System.Collections.Generic.HashSet[int]]::new()
$changed = 0
foreach ($override in $configuration.overrides) {
    $index = [int]$override.index
    if ($index -lt 0 -or $index -ge $ItemCount -or -not $seen.Add($index)) {
        throw "Invalid or duplicate item index '$index'."
    }

    $record = Get-PlainRecord -Buffer $bytes -Index $index
    $current = Get-NameBytes -Record $record
    $expected = Convert-HexToBytes -Hex ([string]$override.expectedBytesHex)
    $replacement = $StrictUtf8.GetBytes([string]$override.replacement)
    if ($replacement.Length -ge $NameSize) {
        throw "Replacement for item '$index' exceeds $($NameSize - 1) UTF-8 bytes."
    }

    if (Test-ByteSequenceEqual -Left $current -Right $replacement) {
        Write-Output "UNCHANGED=$index NAME=$($override.replacement)"
        continue
    }

    if (-not (Test-ByteSequenceEqual -Left $current -Right $expected)) {
        throw "Item '$index' no longer matches its reviewed source bytes."
    }

    [Array]::Clear($record, 0, $NameSize)
    [Array]::Copy($replacement, 0, $record, 0, $replacement.Length)
    Set-PlainRecord -Buffer $bytes -Index $index -Record $record
    $changed++
    Write-Output "UPDATED=$index NAME=$($override.replacement)"
}

$nonEmpty = 0
$invalidUtf8 = 0
$nonAscii = 0
for ($index = 0; $index -lt $ItemCount; $index++) {
    $record = Get-PlainRecord -Buffer $bytes -Index $index
    $nameBytes = Get-NameBytes -Record $record
    if ($nameBytes.Length -eq 0) {
        continue
    }

    $nonEmpty++
    try {
        $name = $StrictUtf8.GetString($nameBytes)
    }
    catch {
        $invalidUtf8++
        continue
    }

    if ($name -match '[^\x00-\x7F]') {
        $nonAscii++
    }
}

if ($invalidUtf8 -ne 0) {
    throw "Canonical English catalog still contains '$invalidUtf8' invalid UTF-8 item names."
}

$newChecksum = Get-Checksum -Buffer $bytes -Length $dataLength -Key $ChecksumKey
[Array]::Copy([BitConverter]::GetBytes([uint32]$newChecksum), 0, $bytes, $dataLength, 4)

if ($Apply -and $changed -gt 0) {
    [System.IO.File]::WriteAllBytes($catalogPath, $bytes)
}

$sha = [System.Security.Cryptography.SHA256]::Create()
try {
    $candidateHash = ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '')
}
finally {
    $sha.Dispose()
}

Write-Output "CATALOG=$catalogPath"
Write-Output "MODE=$(if ($Apply) { 'APPLY' } else { 'PREVIEW' })"
Write-Output "CHANGED=$changed"
Write-Output "NON_EMPTY=$nonEmpty"
Write-Output "INVALID_UTF8=$invalidUtf8"
Write-Output "NON_ASCII=$nonAscii"
Write-Output "CHECKSUM=$newChecksum"
Write-Output "CANDIDATE_SHA256=$candidateHash"
Write-Output 'CANONICAL_ITEM_NAMES=PASS'
