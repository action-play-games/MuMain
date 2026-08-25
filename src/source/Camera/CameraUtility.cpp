// CameraUtility.cpp - Camera movement and positioning utilities
// Extracted from ZzzScene.cpp as part of scene refactoring

#include "stdafx.h"
#include "Core/Input/KeyState.h"
#include "CameraUtility.h"
#include "CameraManager.h"
#include "Camera/CameraMove.h"
#include "Render/Terrain/ZzzLodTerrain.h"
#include "UI/Legacy/UIManager.h"

// External variable declarations
extern short g_shCameraLevel;
extern float g_fSpecialHeight;

// Function-key edge-trigger state. We poll via GetAsyncKeyState every frame,
// so we need to remember whether the key was already held last frame to fire
// each binding once per press instead of on every tick.
namespace
{
    bool s_bF9KeyPressed  = false;  // F9  — cycle camera mode
    bool s_bF11KeyPressed = false;  // F11 — reset active view
    bool s_bZoomInKeyPressed = false;
    bool s_bZoomOutKeyPressed = false;
}

/**
 * @brief Handles the camera-related function keys (F9, F11).
 *
 * Lives at this layer so the bindings work the same regardless of which
 * camera is active. F10 (zoom lock) is handled directly in Winmain's
 * WM_SYSKEYDOWN case because Windows reserves F10 as a system key and
 * polling GetAsyncKeyState was racing with focus/loading frames.
 */
static void HandleCameraHotkeys()
{
    const bool bF9Down  = Core::Input::IsKeyDown(VK_F9);
    const bool bF11Down = Core::Input::IsKeyDown(VK_F11);
    const bool bZoomInDown = Core::Input::IsKeyDown(VK_OEM_PLUS)
        || Core::Input::IsKeyDown(VK_ADD);
    const bool bZoomOutDown = Core::Input::IsKeyDown(VK_OEM_MINUS)
        || Core::Input::IsKeyDown(VK_SUBTRACT);
    const bool bTextInputActive = g_pUIManager != nullptr
        && g_pUIManager->IsInputEnable();

    if (bF9Down && !s_bF9KeyPressed)
        CameraManager::Instance().CycleToNextMode();
    if (bF11Down && !s_bF11KeyPressed)
        CameraManager::Instance().ResetActiveView();
    if (!bTextInputActive && bZoomInDown && !s_bZoomInKeyPressed)
        CameraManager::Instance().AdjustZoom(1);
    if (!bTextInputActive && bZoomOutDown && !s_bZoomOutKeyPressed)
        CameraManager::Instance().AdjustZoom(-1);

    s_bF9KeyPressed  = bF9Down;
    s_bF11KeyPressed = bF11Down;
    s_bZoomInKeyPressed = bZoomInDown;
    s_bZoomOutKeyPressed = bZoomOutDown;
}

/**
 * @brief Main camera controller - delegates to CameraManager
 * @return True if camera is locked
 */
bool MoveMainCamera()
{
    HandleCameraHotkeys();

    // Update active camera through manager
    bool result = CameraManager::Instance().Update();

    // Cache active camera pointer for TestFrustrum shim
    CacheActiveFrustum();

    return result;
}
