#pragma once

namespace CfgSections
{
    inline constexpr wchar_t CfgSectionWindow[]     = L"Window";
    inline constexpr wchar_t CfgSectionGraphics[]   = L"Graphics";
    inline constexpr wchar_t CfgSectionAudio[]      = L"Audio";
    inline constexpr wchar_t CfgSectionUI[]         = L"UI";
    inline constexpr wchar_t CfgSectionLogin[]      = L"LOGIN";
    inline constexpr wchar_t CfgSectionConnectionSettings[] = L"CONNECTION SETTINGS";
    inline constexpr wchar_t CfgSectionCamera[] = L"Camera";
    inline constexpr wchar_t CfgSectionRender[] = L"Render";
    inline constexpr wchar_t CfgSectionKeyBindings[] = L"KeyBindings";
}

namespace CfgKeys
{
    // Window
    inline constexpr wchar_t CfgKeyWidth[]      = L"Width";
    inline constexpr wchar_t CfgKeyHeight[]     = L"Height";
    inline constexpr wchar_t CfgKeyWindowed[]   = L"Windowed";

    // Audio — volume 0 = off, >0 = on (no separate Enabled flag).
    inline constexpr wchar_t CfgKeySoundVolume[]  = L"SoundVolume";
    inline constexpr wchar_t CfgKeyMusicVolume[] = L"MusicVolume";

    // Login
    inline constexpr wchar_t CfgKeyRememberMe[]        = L"RememberMe";
    inline constexpr wchar_t CfgKeySavePassword[]      = L"SavePassword";
    inline constexpr wchar_t CfgKeyLanguage[]          = L"Language";
    inline constexpr wchar_t CfgKeyEncryptedUsername[] = L"EncryptedUsername";
    inline constexpr wchar_t CfgKeyEncryptedPassword[] = L"EncryptedPassword";

    // Connection
    inline constexpr wchar_t CfgKeyServerIP[]   = L"ServerIP";
    inline constexpr wchar_t CfgKeyServerPort[] = L"ServerPort";

    // UI
    inline constexpr wchar_t CfgKeyUILocale[] = L"Locale";
    inline constexpr wchar_t CfgKeyFont[]     = L"Font";

    // Camera
    inline constexpr wchar_t CfgKeyZoom[] = L"Zoom";

    // Render
    // DXP-08: Core Profile GL context flip. 0 = compatibility (rollback), 1 = core.
    inline constexpr wchar_t CfgKeyCoreProfile[] = L"CoreProfile";
    // GLP-08: ceiling on the requested core-profile GL context version, e.g. "4.3". Empty
    // (default) tries the highest of {4.5, 4.3, 3.3} the driver will grant. Rollback path for a
    // driver that mishandles the descending attempt loop.
    inline constexpr wchar_t CfgKeyMaxGLVersion[] = L"MaxGLVersion";
    inline constexpr wchar_t CfgKeyCameraYaw[] = L"Yaw";
    inline constexpr wchar_t CfgKeyCameraPitch[] = L"Pitch";

    // Local, per-computer shortcuts.  The values are Windows virtual-key codes
    // so they can be read without depending on a particular keyboard layout.
    inline constexpr wchar_t CfgKeyPotion1[] = L"Potion1";
    inline constexpr wchar_t CfgKeyPotion2[] = L"Potion2";
    inline constexpr wchar_t CfgKeyPotion3[] = L"Potion3";
    inline constexpr wchar_t CfgKeyPotion4[] = L"Potion4";
    inline constexpr wchar_t CfgKeyChat[] = L"Chat";
    inline constexpr wchar_t CfgKeyFriends[] = L"Friends";
    inline constexpr wchar_t CfgKeyInventory[] = L"Inventory";
    inline constexpr wchar_t CfgKeyCharacter[] = L"Character";
    inline constexpr wchar_t CfgKeyQuest[] = L"Quest";
    inline constexpr wchar_t CfgKeyParty[] = L"Party";
    inline constexpr wchar_t CfgKeyGuild[] = L"Guild";
    inline constexpr wchar_t CfgKeyMasterLevel[] = L"MasterLevel";
    inline constexpr wchar_t CfgKeyWindowMenu[] = L"WindowMenu";
    inline constexpr wchar_t CfgKeyCommand[] = L"Command";
    inline constexpr wchar_t CfgKeyHelp[] = L"Help";
    inline constexpr wchar_t CfgKeyChatCommands[] = L"ChatCommands";
    inline constexpr wchar_t CfgKeyMoveMap[] = L"MoveMap";
    inline constexpr wchar_t CfgKeyMiniMap[] = L"MiniMap";
    inline constexpr wchar_t CfgKeyCashShop[] = L"CashShop";
    inline constexpr wchar_t CfgKeyGensRanking[] = L"GensRanking";
    inline constexpr wchar_t CfgKeyMuHelper[] = L"MuHelper";
}

namespace CfgDefaults
{
    inline constexpr int  CfgDefaultWindowWidth  = 1024;
    inline constexpr int  CfgDefaultWindowHeight = 768;
    inline constexpr bool CfgDefaultWindowed     = true;

    inline constexpr int  CfgDefaultSoundVolume = 5;
    inline constexpr int  CfgDefaultMusicVolume = 5;

    inline constexpr bool CfgDefaultRememberMe = false;
    inline constexpr bool CfgDefaultSavePassword = false;
    inline constexpr wchar_t CfgDefaultLanguage[] = L"Eng";
    inline constexpr wchar_t CfgDefaultEncryptedUsername[] = L"";
    inline constexpr wchar_t CfgDefaultEncryptedPassword[] = L"";

    inline constexpr wchar_t CfgDefaultServerIP[] = L"127.127.127.127";
    inline constexpr int CfgDefaultServerPort = 44406;

    inline constexpr int CfgDefaultZoom = 1735;  // OrbitalCamera DEFAULT_RADIUS — matches Default-cam camera-to-Hero distance
    inline constexpr int CfgDefaultCameraYaw = 0;
    inline constexpr int CfgDefaultCameraPitch = 0;

    // I18N locale code; "en" is the default the resx generator falls back to.
    inline constexpr wchar_t CfgDefaultUILocale[] = L"en";

    // UI font family name. Empty = each platform's built-in default (Tahoma on
    // Windows, fontconfig "sans-serif" on Linux), so the look is unchanged until
    // the user picks a font. Any value is passed through as the GDI face name.
    inline constexpr wchar_t CfgDefaultFont[] = L"";

    // DXP-08 Stage G: flipped to default-on after DXP-08a/DXP-09 prerequisites were fixed and
    // soak-confirmed clean under CoreProfile=1 (2026-08-01). Set CoreProfile=0 in config.ini to
    // opt back into the compatibility-profile rollback path.
    inline constexpr bool CfgDefaultCoreProfile = true;

    // GLP-08: empty = no cap, try the highest core context available.
    inline constexpr wchar_t CfgDefaultMaxGLVersion[] = L"";

    inline constexpr int CfgDefaultPotion1 = 'Q';
    inline constexpr int CfgDefaultPotion2 = 'E';
    inline constexpr int CfgDefaultPotion3 = 'R';
    inline constexpr int CfgDefaultPotion4 = 'F';
    inline constexpr int CfgDefaultChat = VK_RETURN;
    inline constexpr int CfgDefaultFriends = 'N';
    inline constexpr int CfgDefaultInventory = 'I';
    inline constexpr int CfgDefaultCharacter = 'H';
    inline constexpr int CfgDefaultQuest = 'T';
    inline constexpr int CfgDefaultParty = 'P';
    inline constexpr int CfgDefaultGuild = 'G';
    inline constexpr int CfgDefaultMasterLevel = 'L';
    inline constexpr int CfgDefaultWindowMenu = 'U';
    inline constexpr int CfgDefaultCommand = 'O';
    inline constexpr int CfgDefaultHelp = VK_F1;
    inline constexpr int CfgDefaultChatCommands = 'C';
    inline constexpr int CfgDefaultMoveMap = 'M';
    inline constexpr int CfgDefaultMiniMap = VK_TAB;
    inline constexpr int CfgDefaultCashShop = 'J';
    inline constexpr int CfgDefaultGensRanking = 'B';
    inline constexpr int CfgDefaultMuHelper = VK_HOME;
}
