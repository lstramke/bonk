package ui

import rl "vendor:raylib"

UI_Controller :: struct {
    layer_state: ^UI_Layer_State,
    pending_action: UI_Action,
}

init_ui_controller :: proc(layer_state: ^UI_Layer_State) -> UI_Controller {
    return UI_Controller{layer_state = layer_state}
}

update_ui :: proc(controller: ^UI_Controller) {
    if controller.pending_action.kind != .NONE {
        ui_controller_apply_action(controller, controller.pending_action)
        controller.pending_action = {}
        return
    }

    layer_state := controller.layer_state
    if !ui_layer_state_has_overlays(layer_state) &&
       layer_state.active_screen == .GAMEPLAY &&
       rl.IsKeyPressed(rl.KeyboardKey.P) {
        ui_controller_apply_action(controller, create_open_overlay_action(.PAUSE))
    }
}

draw_ui :: proc(controller: ^UI_Controller) {
    layer_state := controller.layer_state
    if ui_layer_state_has_overlays(layer_state) {
        rl.GuiLock()
        draw_active_screen(layer_state.active_screen, false)
        rl.GuiUnlock()
    } else {
        controller.pending_action = draw_active_screen(layer_state.active_screen, true)
    }

    overlay_count := len(layer_state.overlays)
    if overlay_count == 0 {
        return
    }

    for index in 0..<(overlay_count - 1) {
        rl.GuiLock()
        draw_overlay(layer_state.overlays[index], index, false)
        rl.GuiUnlock()
    }

    top_index := overlay_count - 1
    controller.pending_action = draw_overlay(layer_state.overlays[top_index], top_index, true)
}

@(private="file")
draw_active_screen :: proc(screen: Screen_ID, interactive: bool) -> UI_Action {
    switch screen {
    case .HOME:
        return draw_home_screen(interactive)
    case .SETTINGS:
        return draw_settings_screen(interactive)
    case .GAME_SETUP:
        return draw_game_setup_screen(interactive)
    case .GAMEPLAY:
        return draw_gameplay_screen()
    }

    return {}
}

@(private="file")
draw_overlay :: proc(
    overlay: Overlay_ID,
    index: int,
    interactive: bool,
) -> UI_Action {
    x := (rl.GetScreenWidth() - 440) / 2 + i32(index) * 24
    y := (rl.GetScreenHeight() - 240) / 2 - i32(index) * 24

    switch overlay {
    case .PAUSE:
        return draw_pause_overlay(x, y, interactive)
    case .SETTINGS:
        return draw_settings_overlay(x, y, interactive)
    case .CONFIRMATION:
        return draw_confirmation_overlay(x, y, interactive)
    }

    return {}
}

@(private="file")
ui_controller_apply_action :: proc(controller: ^UI_Controller, action: UI_Action) {
    layer_state := controller.layer_state
    switch action.kind {
    case .NONE:
    case .SWITCH_SCREEN:
        ui_manager_switch_screen(layer_state, action.screen)
    case .OPEN_OVERLAY:
        add_overlay(layer_state, action.overlay)
    case .CLOSE_OVERLAY:
        close_overlay(layer_state)
    }
}
