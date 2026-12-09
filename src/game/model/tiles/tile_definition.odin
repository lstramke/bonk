package tiles

import "../utils"

Tile_Definition :: struct {
    id: string,
    name: string,
    sprite: utils.Visual,
    destructable: bool,
    walkable: bool,
    events: []Tile_Event
} 
