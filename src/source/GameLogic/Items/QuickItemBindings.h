#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace GameLogic::Items::QuickBindings
{
    inline constexpr std::size_t SlotCount = 4;
    inline constexpr std::uint8_t UnboundItemOffset = 0xFF;
    inline constexpr int UnboundItemType = -1;

    using EncodedValues = std::array<std::uint8_t, SlotCount>;

    constexpr bool IsLegacyUninitialized(const EncodedValues& itemOffsets)
    {
        for (std::size_t index = 0; index < SlotCount; ++index)
        {
            if (itemOffsets[index] != 0)
            {
                return false;
            }
        }

        return true;
    }

    constexpr EncodedValues NormalizeLegacyUninitialized(const EncodedValues& itemOffsets)
    {
        if (!IsLegacyUninitialized(itemOffsets))
        {
            return itemOffsets;
        }

        EncodedValues normalized{};
        normalized.fill(UnboundItemOffset);
        return normalized;
    }

    constexpr int DecodeItemType(std::uint8_t itemOffset, int potionItemGroupStart)
    {
        return itemOffset == UnboundItemOffset
            ? UnboundItemType
            : potionItemGroupStart + itemOffset;
    }

    constexpr bool MatchesExactItem(
        int boundItemType,
        int boundItemLevel,
        int candidateItemType,
        int candidateItemLevel)
    {
        return boundItemType != UnboundItemType
            && boundItemType == candidateItemType
            && boundItemLevel == candidateItemLevel;
    }
}
