package ui

import rl "vendor:raylib"

draw_settings_screen :: proc(interactive: bool) -> UI_Action {
    rl.ClearBackground(rl.DARKGREEN)
    rl.DrawText("SETTINGS", 32, 32, 36, rl.RAYWHITE)

    return draw_settings_content(
        32,
        92,
        152,
        interactive,
        "Back to Home",
        create_switch_screen_action(.HOME),
    )
}

draw_settings_content :: proc(
    x, description_y, button_y: i32,
    interactive: bool,
    back_label: cstring,
    back_action: UI_Action,
) -> UI_Action {
    rl.DrawText("Example: options grouped into tabs.", x, description_y, 20, rl.RAYWHITE)

    back_clicked := rl.GuiButton(
        rl.Rectangle{x = f32(x), y = f32(button_y), width = 180, height = 48},
        back_label,
    )
    if interactive && (back_clicked || rl.IsKeyPressed(rl.KeyboardKey.ENTER)) {
        return back_action
    }

    return {}
}
