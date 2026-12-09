package tiles

Tile_Event_Trigger :: enum {
    HIT_FROM_BELOW,
    DESTROY
}

tile_event_trigger_from_string :: proc(name: string) -> (Tile_Event_Trigger, bool) {
    switch name {
        case "hit_from_below":
            return .HIT_FROM_BELOW, true
        case "destroy":
            return .DESTROY, true
        case:
            return nil, false
    }
}
