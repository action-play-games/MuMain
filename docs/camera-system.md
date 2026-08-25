# Camera System

User guide for the in-game cameras. Covers what cameras you can switch
between, the keys to control them, and the player-visible changes that
landed in this rework.

For the in-editor tuning UI, see [`dev-editor.md`](dev-editor.md).

---

## Cameras

| Camera | Where | Notes |
|--------|-------|-------|
| **Default** | Everywhere | Original third-person follow. |
| **Orbital** | Gameplay maps only | Mouse wheel or middle-mouse drag to look around. |
| **FreeFly** | Editor only | Free-look spectator. Not in Release builds. |

Switching cameras outside gameplay (login, character select) is not
supported - only the Default camera runs there. Leaving a gameplay map
automatically returns you to Default.

---

## Controls

| Key | Action |
|-----|--------|
| **F9** | Cycle to the next camera (Default ↔ Orbital). |
| **F10** | Lock or unlock player-controlled camera input. Default is **unlocked**. While locked, keyboard zoom and Orbital mouse rotation are disabled. |
| **F11** | Emergency reset of the active camera. Default returns to its starting zoom rung; Orbital also resets rotation. This remains available while F10 is locked. |
| **-** | Move the active gameplay camera one step closer. |
| **+** | Move the active gameplay camera one step farther away. The numeric keypad is also supported. |
| **Mouse wheel** | Rotate the Orbital camera horizontally in 10-degree steps. |
| **Middle-mouse drag** | Fine horizontal and vertical rotation of the Orbital camera. |

Camera shortcuts are disabled outside gameplay, and `+`/`-` are ignored while
a text field or chat entry owns the keyboard. F10 locks `+`/`-`, the Orbital
wheel and middle-mouse rotation until pressed again. F11 deliberately bypasses
that lock so the player can always recover from an uncomfortable angle.

---

## What's new

- **F10 camera-input lock and F11 emergency reset.** Both keys work with
  whichever camera is currently active, and F11 remains available while locked.
- **Keyboard zoom and orbital orientation remember the last setting** across
  sessions (saved under `[Camera]` as `Zoom`, `Yaw`, and `Pitch`).
- **Eight Default zoom rungs** (was five). The ladder now adds three
  closer-in steps below the previous floor; the starting rung sits one
  step in from the original middle. F11 returns you to that starting rung.
- **Per-map camera overrides removed.** Castle Siege, PK Field, the
  6th-character home, and a few others used to forcibly clamp or reposition
  the camera. They now all share the same Default-camera zoom range.
- **Widescreen rendering fix.** On 16:9 the upper-left and upper-right
  screen corners no longer show missing terrain.
- **Editor-only:** the FreeFly cone overlay now draws coloured lines on
  the ground showing where the spectated camera's view actually meets the
  terrain - red at the near edge, yellow at the far edge.

---

## For developers

If you want the architecture, code layout, or tuning sliders, see
[`dev-editor.md`](dev-editor.md) and the merged PRs that introduced this:
[#335](https://github.com/sven-n/MuMain/pull/335) (3D camera rework) and
[#364](https://github.com/sven-n/MuMain/pull/364) (zoom controls).
