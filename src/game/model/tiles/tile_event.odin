package tiles

Tile_Event :: struct {
    trigger: Tile_Event_Trigger,
    action: Tile_Action,
    cooldown: f64,
    event_sprite: string //visual
}