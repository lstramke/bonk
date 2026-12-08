package tiles

Tile_Definition :: struct {
    id: string,
    name: string,
    sprite: string, //visual
    destructable: bool,
    walkable: bool,
    events: []Tile_Event
} 