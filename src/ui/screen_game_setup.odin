package ui

import rl "vendor:raylib"

draw_game_setup_screen :: proc(interactive: bool) -> UI_Action {
    rl.ClearBackground(rl.DARKBROWN)
    rl.DrawText("GAME SETUP", 32, 32, 36, rl.RAYWHITE)
    rl.DrawText("Example: choose and configure a match.", 32, 92, 20, rl.RAYWHITE)

    back_clicked := rl.GuiButton(rl.Rectangle{x = 32, y = 152, width = 180, height = 48}, "Back to Home")
    if interactive && back_clicked {
        return create_switch_screen_action(.HOME)
    }

    start_clicked := rl.GuiButton(rl.Rectangle{x = 232, y = 152, width = 180, height = 48}, "Start Game")
    if interactive && (start_clicked || rl.IsKeyPressed(rl.KeyboardKey.ENTER)) {
        return create_switch_screen_action(.GAMEPLAY)
    }

    return {}
}
