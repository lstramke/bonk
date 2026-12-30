package ui

import "base:runtime"

UI_Layer_State :: struct {
    active_screen: Screen_ID,
    overlays: [dynamic]Overlay_ID,
}

init_ui_layer_state :: proc(allocator: runtime.Allocator) -> UI_Layer_State {
    return UI_Layer_State {
        active_screen = .HOME,
        overlays = make([dynamic]Overlay_ID, allocator),
    }
}

destroy_ui_layer_state :: proc(ui_layer_state: ^UI_Layer_State) {
    delete(ui_layer_state.overlays)
}

ui_manager_switch_screen :: proc(ui_layer_state: ^UI_Layer_State, screen: Screen_ID) {
    ui_layer_state.active_screen = screen
    resize(&ui_layer_state.overlays, 0)
}

add_overlay :: proc(ui_layer_state: ^UI_Layer_State, overlay: Overlay_ID) {
    append(&ui_layer_state.overlays, overlay)
}

close_overlay :: proc(ui_layer_state: ^UI_Layer_State) -> bool {
    if len(ui_layer_state.overlays) == 0 {
        return false
    }

    resize(&ui_layer_state.overlays, len(ui_layer_state.overlays) - 1)
    return true
}

ui_layer_state_has_overlays :: proc(ui_layer_state: ^UI_Layer_State) -> bool {
    return len(ui_layer_state.overlays) > 0
}
