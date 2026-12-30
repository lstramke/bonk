package ui

import rl "vendor:raylib"

draw_settings_overlay :: proc(x, y: i32, interactive: bool) -> UI_Action {
    rl.DrawRectangle(x, y, 440, 240, rl.SKYBLUE)
    rl.DrawText("SETTINGS OVERLAY", x + 24, y + 20, 28, rl.RAYWHITE)

    return draw_settings_content(
        x + 24,
        y + 64,
        y + 112,
        interactive,
        "Back to pause",
        create_close_overlay_action(),
    )
}
