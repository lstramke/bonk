package ui

import rl "vendor:raylib"

draw_confirmation_overlay :: proc(x, y: i32, interactive: bool) -> UI_Action {
    rl.DrawRectangle(x, y, 440, 240, rl.MAROON)
    rl.DrawText("CONFIRMATION", x + 24, y + 20, 28, rl.RAYWHITE)
    rl.DrawText("Example: a temporary confirmation dialog.", x + 24, y + 64, 16, rl.RAYWHITE)

    close_clicked := rl.GuiButton(rl.Rectangle{x = f32(x + 24), y = f32(y + 112), width = 180, height = 40}, "Close")
    if interactive && (close_clicked || rl.IsKeyPressed(rl.KeyboardKey.ENTER)) {
        return create_close_overlay_action()
    }

    rl.DrawText("Enter: close", x + 24, y + 196, 16, rl.RAYWHITE)
    return {}
}
