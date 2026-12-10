package tiles

import "../utils"

Tile_Event :: struct {
    trigger: Tile_Event_Trigger,
    action: Tile_Action,
    cooldown: f64,
    event_sprite: utils.Visual,
}

tile_event_equals :: proc(a, b: Tile_Event) -> bool {
    return a.trigger == b.trigger &&
        a.action == b.action &&
        a.cooldown == b.cooldown &&
        utils.visual_equals(a.event_sprite, b.event_sprite)
}
