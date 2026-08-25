#pragma once

namespace Data::Translation::CanonicalGameData
{
    // Item and NPC names are stable game identifiers. They intentionally do
    // not follow the interface locale; descriptions and gameplay text do.
    inline constexpr wchar_t ItemCatalogPath[] = L"Data\\Local\\Eng\\Item_Eng.bmd";
    inline constexpr wchar_t NpcNameCatalogPath[] = L"Data\\Local\\Eng\\NpcName_Eng.txt";
}
