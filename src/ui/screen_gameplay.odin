package ui

import rl "vendor:raylib"

draw_gameplay_screen :: proc() -> UI_Action {
    rl.ClearBackground(rl.DARKPURPLE)
    rl.DrawText("GAMEPLAY", 32, 32, 36, rl.RAYWHITE)
    rl.DrawText("Example: game rendering with the HUD.", 32, 92, 20, rl.RAYWHITE)
    rl.DrawText("Press P to open the pause menu.", 32, 132, 20, rl.RAYWHITE)
    return {}
}
