package ui

import rl "vendor:raylib"

draw_pause_overlay :: proc(x, y: i32, interactive: bool) -> UI_Action {
    rl.DrawRectangle(x, y, 440, 240, rl.ORANGE)
    rl.DrawText("PAUSE", x + 24, y + 20, 28, rl.RAYWHITE)

    resume_clicked := rl.GuiButton(rl.Rectangle{x = f32(x + 24), y = f32(y + 76), width = 180, height = 40}, "Resume")
    if interactive && (resume_clicked || rl.IsKeyPressed(rl.KeyboardKey.ENTER)) {
        return create_close_overlay_action()
    }

    settings_clicked := rl.GuiButton(rl.Rectangle{x = f32(x + 236), y = f32(y + 76), width = 180, height = 40}, "Settings")
    if interactive && settings_clicked {
        return create_open_overlay_action(.SETTINGS)
    }

    home_clicked := rl.GuiButton(rl.Rectangle{x = f32(x + 24), y = f32(y + 132), width = 180, height = 40}, "Home")
    if interactive && home_clicked {
        return create_switch_screen_action(.HOME)
    }

    rl.DrawText("Enter: resume", x + 24, y + 196, 16, rl.RAYWHITE)
    return {}
}
