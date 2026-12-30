package ui

UI_Action :: struct {
    kind: UI_Action_Kind,
    screen: Screen_ID,
    overlay: Overlay_ID,
}

create_switch_screen_action :: proc(screen: Screen_ID) -> UI_Action {
    return UI_Action{kind = .SWITCH_SCREEN, screen = screen}
}

create_open_overlay_action :: proc(overlay: Overlay_ID) -> UI_Action {
    return UI_Action{kind = .OPEN_OVERLAY, overlay = overlay}
}

create_close_overlay_action :: proc() -> UI_Action {
    return UI_Action{kind = .CLOSE_OVERLAY}
}

UI_Action_Kind :: enum {
    NONE,
    SWITCH_SCREEN,
    OPEN_OVERLAY,
    CLOSE_OVERLAY,
}
