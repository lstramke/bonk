package tiles

import "../utils"

Tile_Definition :: struct {
    id: string,
    name: string,
    sprite: utils.Visual,
    destructable: bool,
    walkable: bool,
    events: []Tile_Event,
}

tile_definition_equals :: proc(a, b: Tile_Definition) -> bool {
    if a.id != b.id ||
        a.name != b.name ||
        !utils.visual_equals(a.sprite, b.sprite) ||
        a.destructable != b.destructable ||
        a.walkable != b.walkable ||
        len(a.events) != len(b.events) {
        return false
    }

    for i in 0 ..< len(a.events) {
        if !tile_event_equals(a.events[i], b.events[i]) {
            return false
        }
    }

    return true
}
