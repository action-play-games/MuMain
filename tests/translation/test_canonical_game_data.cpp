#include "doctest.h"

#include "Data/Translation/CanonicalGameData.h"

#include <string_view>

TEST_CASE("item and NPC names use the canonical English catalogs")
{
    using namespace Data::Translation::CanonicalGameData;

    CHECK(std::wstring_view(ItemCatalogPath) == L"Data\\Local\\Eng\\Item_Eng.bmd");
    CHECK(std::wstring_view(NpcNameCatalogPath) == L"Data\\Local\\Eng\\NpcName_Eng.txt");
}
