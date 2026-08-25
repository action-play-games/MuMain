mu_add_test(
    NAME test_legacy_text_encoding
    SOURCES
        test_legacy_text_encoding.cpp
        test_canonical_game_data.cpp
        ${CMAKE_SOURCE_DIR}/src/source/Data/Translation/LegacyTextEncoding.cpp
)
