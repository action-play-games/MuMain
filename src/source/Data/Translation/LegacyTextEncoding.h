#pragma once

#include <cstddef>

namespace Data::Translation::LegacyText
{
    std::size_t ConvertWindows1252ToWide(
        wchar_t* target,
        std::size_t targetCapacity,
        const char* source,
        std::size_t sourceLength) noexcept;
}
