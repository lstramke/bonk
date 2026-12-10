package tiles

Tile_Action :: enum {
    DROP_ITEM
}

tile_action_from_string :: proc(name: string) -> (Tile_Action, bool) {
    switch name {
        case "drop_item":
            return .DROP_ITEM, true
        case:
            return nil, false
    }
}
