[CmdletBinding()]
param(
    [switch]$Apply,

    [Parameter()]
    [string]$RepositoryRoot,

    [Parameter()]
    [string]$OverridesPath
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
    $RepositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
}

if ([string]::IsNullOrWhiteSpace($OverridesPath)) {
    $OverridesPath = Join-Path $PSScriptRoot 'portuguese-overrides.json'
}

$BuxKey = [byte[]](0xFC, 0xCF, 0xAB)
$QuestRecordCount = 200
$QuestRecordSize = 744
$QuestTitleOffset = 6
$QuestTitleCapacity = 32
$MaximumQuestWordLength = 1024

$Utf8 = [System.Text.UTF8Encoding]::new($false, $true)
$Windows1252 = [System.Text.Encoding]::GetEncoding(
    1252,
    [System.Text.EncoderFallback]::ExceptionFallback,
    [System.Text.DecoderFallback]::ExceptionFallback)

function Convert-BuxBytes {
    param([Parameter(Mandatory)][byte[]]$Bytes)

    $result = [byte[]]::new($Bytes.Length)
    for ($i = 0; $i -lt $Bytes.Length; $i++) {
        $result[$i] = $Bytes[$i] -bxor $BuxKey[$i % $BuxKey.Length]
    }

    return ,$result
}

function Get-Sha256 {
    param([Parameter(Mandatory)][byte[]]$Bytes)

    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-', '').ToLowerInvariant()
    }
    finally {
        $sha.Dispose()
    }
}

function Test-ByteArraysEqual {
    param(
        [Parameter(Mandatory)][byte[]]$Left,
        [Parameter(Mandatory)][byte[]]$Right)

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

function Get-SafeTargetPath {
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$RelativePath)

    $rootPath = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    $targetPath = [IO.Path]::GetFullPath((Join-Path $rootPath $RelativePath))
    if (-not $targetPath.StartsWith($rootPath, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Target path escapes the repository root: $targetPath"
    }

    if (-not [IO.File]::Exists($targetPath)) {
        throw "Required target file was not found: $targetPath"
    }

    return $targetPath
}

function Get-QuestTitle {
    param(
        [Parameter(Mandatory)][byte[]]$FileBytes,
        [Parameter(Mandatory)][int]$Record)

    $offset = $Record * $QuestRecordSize
    $encryptedRecord = [byte[]]::new($QuestRecordSize)
    [Array]::Copy($FileBytes, $offset, $encryptedRecord, 0, $QuestRecordSize)
    $plainRecord = Convert-BuxBytes $encryptedRecord
    $length = 0
    while ($length -lt $QuestTitleCapacity -and $plainRecord[$QuestTitleOffset + $length] -ne 0) {
        $length++
    }

    return $Utf8.GetString($plainRecord, $QuestTitleOffset, $length)
}

function Update-QuestTitles {
    param(
        [Parameter(Mandatory)][byte[]]$OriginalBytes,
        [Parameter(Mandatory)][object[]]$Overrides)

    $expectedSize = $QuestRecordCount * $QuestRecordSize
    if ($OriginalBytes.Length -ne $expectedSize) {
        throw "Quest_por.bmd has $($OriginalBytes.Length) bytes; expected $expectedSize."
    }

    $result = [byte[]]::new($OriginalBytes.Length)
    [Array]::Copy($OriginalBytes, $result, $OriginalBytes.Length)
    $seen = [Collections.Generic.HashSet[int]]::new()

    foreach ($override in $Overrides) {
        $record = [int]$override.record
        $value = [string]$override.value
        if ($record -lt 0 -or $record -ge $QuestRecordCount) {
            throw "Quest title record is outside 0..$($QuestRecordCount - 1): $record"
        }

        if (-not $seen.Add($record)) {
            throw "Duplicate quest title record in overrides: $record"
        }

        $encoded = $Utf8.GetBytes($value)
        if ($encoded.Length -ge $QuestTitleCapacity) {
            throw "Quest title record $record needs $($encoded.Length) UTF-8 bytes; maximum is $($QuestTitleCapacity - 1): $value"
        }

        $offset = $record * $QuestRecordSize
        $encryptedRecord = [byte[]]::new($QuestRecordSize)
        [Array]::Copy($result, $offset, $encryptedRecord, 0, $QuestRecordSize)
        $plainRecord = Convert-BuxBytes $encryptedRecord
        [Array]::Clear($plainRecord, $QuestTitleOffset, $QuestTitleCapacity)
        [Array]::Copy($encoded, 0, $plainRecord, $QuestTitleOffset, $encoded.Length)
        $updatedRecord = Convert-BuxBytes $plainRecord
        [Array]::Copy($updatedRecord, 0, $result, $offset, $QuestRecordSize)
    }

    foreach ($override in $Overrides) {
        $actual = Get-QuestTitle -FileBytes $result -Record ([int]$override.record)
        if ($actual -cne [string]$override.value) {
            throw "Quest title verification failed for record $($override.record)."
        }
    }

    for ($record = 0; $record -lt $QuestRecordCount; $record++) {
        if ($seen.Contains($record)) {
            continue
        }

        $offset = $record * $QuestRecordSize
        for ($i = 0; $i -lt $QuestRecordSize; $i++) {
            if ($result[$offset + $i] -ne $OriginalBytes[$offset + $i]) {
                throw "Unlisted quest title record $record changed at byte $i."
            }
        }
    }

    return ,$result
}

function Read-QuestWords {
    param([Parameter(Mandatory)][byte[]]$FileBytes)

    $records = [Collections.Generic.List[object]]::new()
    $seen = [Collections.Generic.HashSet[int]]::new()
    $offset = 0
    while ($offset -lt $FileBytes.Length) {
        if (($FileBytes.Length - $offset) -lt 6) {
            throw "QuestWords_por.bmd ends inside a record header at byte $offset."
        }

        $encryptedHeader = [byte[]]::new(6)
        [Array]::Copy($FileBytes, $offset, $encryptedHeader, 0, 6)
        $plainHeader = Convert-BuxBytes $encryptedHeader
        $index = [BitConverter]::ToInt32($plainHeader, 0)
        $length = [BitConverter]::ToUInt16($plainHeader, 4)
        if ($length -gt $MaximumQuestWordLength) {
            throw "Quest word $index declares an invalid length of $length bytes."
        }

        if (($offset + 6 + $length) -gt $FileBytes.Length) {
            throw "Quest word $index extends beyond the end of the file."
        }

        if (-not $seen.Add($index)) {
            throw "Duplicate quest word index: $index"
        }

        $encryptedData = [byte[]]::new($length)
        if ($length -gt 0) {
            [Array]::Copy($FileBytes, $offset + 6, $encryptedData, 0, $length)
        }

        $plainData = Convert-BuxBytes $encryptedData
        $textLength = $plainData.Length
        $hasTrailingNull = $textLength -gt 0 -and $plainData[$textLength - 1] -eq 0
        if ($hasTrailingNull) {
            $textLength--
        }

        $text = $Windows1252.GetString($plainData, 0, $textLength)
        $records.Add([pscustomobject]@{
                Index = $index
                Text = $text
                HasTrailingNull = $hasTrailingNull
                EncryptedHeader = $encryptedHeader
                EncryptedData = $encryptedData
            })
        $offset += 6 + $length
    }

    return ,$records.ToArray()
}

function Update-QuestWords {
    param(
        [Parameter(Mandatory)][byte[]]$OriginalBytes,
        [Parameter(Mandatory)][object[]]$Overrides)

    $records = Read-QuestWords $OriginalBytes
    $byIndex = @{}
    foreach ($override in $Overrides) {
        $index = [int]$override.index
        if ($byIndex.ContainsKey($index)) {
            throw "Duplicate quest word index in overrides: $index"
        }

        $byIndex[$index] = [string]$override.value
    }

    $knownIndices = [Collections.Generic.HashSet[int]]::new()
    foreach ($record in $records) {
        [void]$knownIndices.Add($record.Index)
    }

    foreach ($index in $byIndex.Keys) {
        if (-not $knownIndices.Contains([int]$index)) {
            throw "Quest word override references a missing index: $index"
        }
    }

    $stream = [IO.MemoryStream]::new()
    try {
        foreach ($record in $records) {
            if (-not $byIndex.ContainsKey($record.Index)) {
                $stream.Write($record.EncryptedHeader, 0, $record.EncryptedHeader.Length)
                $stream.Write($record.EncryptedData, 0, $record.EncryptedData.Length)
                continue
            }

            $encodedText = $Windows1252.GetBytes([string]$byIndex[$record.Index])
            $plainDataLength = $encodedText.Length + $(if ($record.HasTrailingNull) { 1 } else { 0 })
            if ($plainDataLength -gt $MaximumQuestWordLength) {
                throw "Quest word $($record.Index) needs $plainDataLength bytes; maximum is $MaximumQuestWordLength."
            }

            $plainData = [byte[]]::new($plainDataLength)
            [Array]::Copy($encodedText, $plainData, $encodedText.Length)
            $plainHeader = [byte[]]::new(6)
            [Array]::Copy([BitConverter]::GetBytes([int]$record.Index), 0, $plainHeader, 0, 4)
            [Array]::Copy([BitConverter]::GetBytes([uint16]$plainDataLength), 0, $plainHeader, 4, 2)
            $encryptedHeader = Convert-BuxBytes $plainHeader
            $encryptedData = Convert-BuxBytes $plainData
            $stream.Write($encryptedHeader, 0, $encryptedHeader.Length)
            $stream.Write($encryptedData, 0, $encryptedData.Length)
        }

        $result = $stream.ToArray()
    }
    finally {
        $stream.Dispose()
    }

    $verifiedRecords = Read-QuestWords $result
    if ($verifiedRecords.Count -ne $records.Count) {
        throw "Quest word record count changed from $($records.Count) to $($verifiedRecords.Count)."
    }

    for ($i = 0; $i -lt $records.Count; $i++) {
        if ($verifiedRecords[$i].Index -ne $records[$i].Index) {
            throw "Quest word ordering changed at position $i."
        }

        if (-not $byIndex.ContainsKey($records[$i].Index)) {
            if (-not (Test-ByteArraysEqual $records[$i].EncryptedHeader $verifiedRecords[$i].EncryptedHeader) -or
                -not (Test-ByteArraysEqual $records[$i].EncryptedData $verifiedRecords[$i].EncryptedData)) {
                throw "Unlisted quest word $($records[$i].Index) changed."
            }
        }
    }

    foreach ($override in $Overrides) {
        $match = $verifiedRecords | Where-Object Index -eq ([int]$override.index)
        if ($match.Text -cne [string]$override.value) {
            throw "Quest word verification failed for index $($override.index)."
        }
    }

    return ,$result
}

function Write-AtomicFile {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][byte[]]$Bytes)

    $operationId = [Guid]::NewGuid().ToString('N')
    $temporaryPath = "$Path.projmu-$operationId.tmp"
    $rollbackPath = "$Path.projmu-$operationId.rollback"
    try {
        [IO.File]::WriteAllBytes($temporaryPath, $Bytes)
        [IO.File]::Replace($temporaryPath, $Path, $rollbackPath)
        [IO.File]::Delete($rollbackPath)
    }
    finally {
        if ([IO.File]::Exists($temporaryPath)) {
            [IO.File]::Delete($temporaryPath)
        }
    }
}

$questPath = Get-SafeTargetPath -Root $RepositoryRoot -RelativePath 'src\bin\Data\Local\Por\Quest_por.bmd'
$questWordsPath = Get-SafeTargetPath -Root $RepositoryRoot -RelativePath 'src\bin\Data\Local\Por\QuestWords_por.bmd'
$overrides = Get-Content -LiteralPath $OverridesPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ([int]$overrides.schemaVersion -ne 1) {
    throw "Unsupported override schema version: $($overrides.schemaVersion)"
}

$originalQuest = [IO.File]::ReadAllBytes($questPath)
$originalQuestWords = [IO.File]::ReadAllBytes($questWordsPath)
$updatedQuest = Update-QuestTitles -OriginalBytes $originalQuest -Overrides @($overrides.questTitles)
$updatedQuestWords = Update-QuestWords -OriginalBytes $originalQuestWords -Overrides @($overrides.questWords)

Write-Host "Quest_por.bmd:      $(Get-Sha256 $originalQuest) -> $(Get-Sha256 $updatedQuest)"
foreach ($override in $overrides.questTitles) {
    Write-Host "  record $($override.record): $($override.value)"
}

Write-Host "QuestWords_por.bmd: $(Get-Sha256 $originalQuestWords) -> $(Get-Sha256 $updatedQuestWords)"
foreach ($override in $overrides.questWords) {
    Write-Host "  index $($override.index): $($override.value)"
}

if ($Apply) {
    Write-AtomicFile -Path $questPath -Bytes $updatedQuest
    Write-AtomicFile -Path $questWordsPath -Bytes $updatedQuestWords
    Write-Host 'APPLY=PASS'
}
else {
    Write-Host 'DRY_RUN=PASS (use -Apply to write the validated changes)'
}
