#include "LegacyTextEncoding.h"

#include <array>

namespace
{
    constexpr std::array<wchar_t, 32> Windows1252Extension = {
        L'\u20AC', L'\u0081', L'\u201A', L'\u0192', L'\u201E', L'\u2026', L'\u2020', L'\u2021',
        L'\u02C6', L'\u2030', L'\u0160', L'\u2039', L'\u0152', L'\u008D', L'\u017D', L'\u008F',
        L'\u0090', L'\u2018', L'\u2019', L'\u201C', L'\u201D', L'\u2022', L'\u2013', L'\u2014',
        L'\u02DC', L'\u2122', L'\u0161', L'\u203A', L'\u0153', L'\u009D', L'\u017E', L'\u0178',
    };

    constexpr wchar_t DecodeWindows1252(const unsigned char value) noexcept
    {
        constexpr unsigned char extensionStart = 0x80;
        constexpr unsigned char extensionEnd = 0x9F;

        if (value >= extensionStart && value <= extensionEnd)
        {
            return Windows1252Extension[value - extensionStart];
        }

        return static_cast<wchar_t>(value);
    }
}

std::size_t Data::Translation::LegacyText::ConvertWindows1252ToWide(
    wchar_t* target,
    const std::size_t targetCapacity,
    const char* source,
    const std::size_t sourceLength) noexcept
{
    if (target == nullptr || targetCapacity == 0)
    {
        return 0;
    }

    target[0] = L'\0';
    if (source == nullptr || sourceLength == 0)
    {
        return 0;
    }

    const std::size_t maximumCharacters = targetCapacity - 1;
    std::size_t written = 0;
    while (written < maximumCharacters && written < sourceLength && source[written] != '\0')
    {
        target[written] = DecodeWindows1252(static_cast<unsigned char>(source[written]));
        ++written;
    }

    target[written] = L'\0';
    return written;
}
