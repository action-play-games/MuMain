# Options Window and Config

Behaviour changes that landed in PR
[#335](https://github.com/sven-n/MuMain/pull/335) for the options window
and the `config.ini` it writes to.

For the camera architecture see [`camera-system.md`](camera-system.md).

---

## What changed

The options window is now **the same window in every scene** (login,
character select, gameplay) - it shares one layout, one apply path, and one
backing config object. There is no separate per-scene options dialog.

What was added on top of that:

- **Resolution and windowed/fullscreen toggle apply without restarting.**
  Switch them at any time from the options window.
- **Volume and render-level sliders round to the nearest level** instead of
  truncating, so the slider endpoints actually reach 0 (mute) and the
  configured maximum.
- **Resolution combo-box clicks no longer leak through** to the checkboxes
  behind the dropdown.
- **Resolution changes go through SDL** (PR
  [#530](https://github.com/sven-n/MuMain/pull/530)), which makes the live
  apply actually work in windowed mode on Windows. Windowed resizes re-center
  the window on the display. Fullscreen picks the closest real display mode
  (or borderless desktop when nothing matches), and the combo and
  `config.ini` record the mode that actually resulted, not the one requested.
- **Language and video choices survive client updates.** The local runtime
  `config.ini` is preserved when ProjMU publishes a new client build.

## What it stores in `config.ini`

Settings are written next to the executable as `config.ini`. The options
window writes to these sections:

- `[Window]` - width, height, windowed flag.
- `[Graphics]` - render levels, vsync, fps limit.
- `[Audio]` - volumes.
- `[Login]` - language, and the remembered-credential keys (`RememberMe`,
  `SavePassword`, `EncryptedUsername`, `EncryptedPassword`); see
  "Remembering login credentials" below.
- `[UI]` - the interface locale (`en`, `es`, or `pt-BR`) and font. The locale
  is synchronized with the legacy English/Spanish/Portuguese asset selection.
- `[ConnectionSettings]`
- `[Camera]` - gameplay camera radius (`Zoom`) and persisted orbital
  orientation (`Yaw` and `Pitch`). Zoom uses `-`/`+`; the mouse wheel rotates
  the orbital camera.

Missing keys fall back to compile-time defaults from
`src/source/Data/GameConfig/GameConfigConstants.h`. If `config.ini` doesn't exist,
it's created the first time anything calls `Save()`.

The supported interface languages for the Americas build are English,
Español, and Português (Brasil). Official character-class names remain in
English in every language (for example, `Dark Knight` and `Magic Gladiator`).

## Controls and quick items

Movement uses the fixed `W`, `A`, `S`, and `D` keys. The four quick-item keys
are configurable and control four independent item slots. A new or unassigned
slot remains empty: buying, collecting, or moving a potion into the inventory
never assigns it automatically. The default quick-item keys are `Q`, `E`, `R`,
and `F`; Friends moves from `F` to `N`. To assign an item, pick the consumable
up with the mouse in the inventory and drop it on the desired HUD quick-item
slot. No keyboard modifier is required. Legacy
characters whose four item slots were stored as an uninitialized zero-filled
configuration are migrated to four empty slots when they enter the game, even
if obsolete item-level bytes are still present. Each slot resolves only the
exact assigned item type and level; healing, mana, ale, and portal items never
substitute for one another. An untouched legacy local layout using exactly
`Z/X/C/V` with Friends on `F` migrates once to `Q/E/R/F` with Friends on `N`;
custom layouts are preserved.

## Remembering login credentials

The login screen has two separate checkboxes:

- **Remember Username** - fills in your account name next time. Safe to leave
  on; only the username is stored.
- **Remember Password** - also stores the password. Because a saved password
  lets anyone using the same computer log into your account, ticking it opens a
  confirmation dialog first; the box only stays ticked if you accept it. Leave
  this off on shared machines (e.g. an internet cafe).

Editing the account or password field clears any stored credentials and turns
Remember Password back off, so an out-of-date password is never left behind.

Stored credentials are obfuscated (not plaintext) and tied to the current
machine and user account, so copying `config.ini` to another machine does not
reveal them. This is protection against a casual reader of the file, not a
determined attacker - which is why saving the password is opt-in.
