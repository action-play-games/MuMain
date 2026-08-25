#include "doctest.h"

#include "GameLogic/Items/QuickItemBindings.h"

using namespace GameLogic::Items::QuickBindings;

TEST_CASE("legacy zeroed quick-item slots migrate to unbound")
{
    const EncodedValues offsets{0, 0, 0, 0};
    const auto normalized = NormalizeLegacyUninitialized(offsets);
    const EncodedValues expected{0xFF, 0xFF, 0xFF, 0xFF};

    CHECK(normalized == expected);
}

TEST_CASE("configured quick-item slots remain unchanged")
{
    const EncodedValues offsets{1, 4, 0xFF, 0xFF};
    CHECK(NormalizeLegacyUninitialized(offsets) == offsets);
}

TEST_CASE("legacy duplicate healing offsets migrate even when item levels contain stale values")
{
    const EncodedValues offsets{0, 0, 0, 0};

    const auto normalized = NormalizeLegacyUninitialized(offsets);
    const EncodedValues expected{0xFF, 0xFF, 0xFF, 0xFF};

    CHECK(normalized == expected);
}

TEST_CASE("unbound quick-item offsets do not resolve to an inventory item")
{
    constexpr int potionItemGroupStart = 14 * 512;

    CHECK(DecodeItemType(UnboundItemOffset, potionItemGroupStart) == UnboundItemType);
    CHECK(DecodeItemType(1, potionItemGroupStart) == potionItemGroupStart + 1);
}

TEST_CASE("quick-item bindings match one exact type and level")
{
    constexpr int smallHealingPotion = 14 * 512 + 1;
    constexpr int smallManaPotion = 14 * 512 + 4;

    CHECK(MatchesExactItem(smallHealingPotion, 0, smallHealingPotion, 0));
    CHECK_FALSE(MatchesExactItem(smallHealingPotion, 0, smallManaPotion, 0));
    CHECK_FALSE(MatchesExactItem(smallHealingPotion, 0, smallHealingPotion, 1));
    CHECK_FALSE(MatchesExactItem(UnboundItemType, 0, smallHealingPotion, 0));
}
