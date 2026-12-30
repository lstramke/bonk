package ui

import rl "vendor:raylib"

draw_home_screen :: proc(interactive: bool) -> UI_Action {
    rl.ClearBackground(rl.DARKBLUE)
    rl.DrawText("HOME", 32, 32, 36, rl.RAYWHITE)
    rl.DrawText("Example: start a game, open settings, or quit.", 32, 92, 20, rl.RAYWHITE)

    play_clicked := rl.GuiButton(rl.Rectangle{x = 32, y = 152, width = 180, height = 48}, "Play")
    if interactive && (play_clicked || rl.IsKeyPressed(rl.KeyboardKey.ENTER)) {
        return create_switch_screen_action(.GAME_SETUP)
    }

    settings_clicked := rl.GuiButton(rl.Rectangle{x = 232, y = 152, width = 180, height = 48}, "Settings")
    if interactive && settings_clicked {
        return create_switch_screen_action(.SETTINGS)
    }

    return {}
}
