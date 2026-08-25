#include "doctest.h"

#include "Data/Translation/LegacyTextEncoding.h"

#include <array>
#include <cwchar>

namespace LegacyText = Data::Translation::LegacyText;

TEST_CASE("Windows-1252 conversion restores the Zyro Portuguese dialogue")
{
    constexpr char source[] =
        "Posso ajud\xE1" "-lo? Minha cole\xE7\xE3o \xE9 muito mais variada do que a de "
        "mercadores comuns. Este \xE9 o segredo do meu sucesso, haha.";
    wchar_t target[160] = {};

    const auto written = LegacyText::ConvertWindows1252ToWide(
        target, std::size(target), source, sizeof(source));

    CHECK(written == std::wcslen(target));
    CHECK(std::wcscmp(
        target,
        L"Posso ajudá-lo? Minha coleção é muito mais variada do que a de mercadores comuns. "
        L"Este é o segredo do meu sucesso, haha.") == 0);
}

TEST_CASE("Windows-1252 conversion preserves Spanish accents")
{
    const std::array<char, 5> source = {
        static_cast<char>(0xCD), 'c', 'a', 'r', 'o',
    };
    wchar_t target[16] = {};

    LegacyText::ConvertWindows1252ToWide(target, std::size(target), source.data(), source.size());

    CHECK(std::wcscmp(target, L"Ícaro") == 0);
}

TEST_CASE("Windows-1252 conversion maps extension characters")
{
    const std::array<char, 3> source = {
        static_cast<char>(0x80), static_cast<char>(0x93), static_cast<char>(0x94),
    };
    wchar_t target[8] = {};

    LegacyText::ConvertWindows1252ToWide(target, std::size(target), source.data(), source.size());

    CHECK(target[0] == L'\u20AC');
    CHECK(target[1] == L'\u201C');
    CHECK(target[2] == L'\u201D');
    CHECK(target[3] == L'\0');
}

TEST_CASE("Windows-1252 conversion stops at a source terminator")
{
    const std::array<char, 7> source = { 'v', 'a', 'l', 'i', 'd', '\0', 'x' };
    wchar_t target[16] = {};

    const auto written = LegacyText::ConvertWindows1252ToWide(
        target, std::size(target), source.data(), source.size());

    CHECK(written == 5);
    CHECK(std::wcscmp(target, L"valid") == 0);
}

TEST_CASE("Windows-1252 conversion truncates and terminates safely")
{
    const std::array<char, 6> source = { 'L', 'o', 'n', 'g', 'e', 'r' };
    wchar_t target[5] = {};

    const auto written = LegacyText::ConvertWindows1252ToWide(
        target, std::size(target), source.data(), source.size());

    CHECK(written == 4);
    CHECK(std::wcscmp(target, L"Long") == 0);
}

TEST_CASE("Windows-1252 conversion guards invalid buffers")
{
    const char source[] = "text";
    wchar_t target[8] = { L'x' };

    CHECK(LegacyText::ConvertWindows1252ToWide(nullptr, 0, source, 4) == 0);
    CHECK(LegacyText::ConvertWindows1252ToWide(target, std::size(target), nullptr, 4) == 0);
    CHECK(target[0] == L'\0');
}
