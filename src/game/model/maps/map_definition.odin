package maps

Map_Definition :: struct {
    id: string,
    name: string,
    description: string,
    tile_size: [2]i64,
    background: string,
    music: Maybe(string),
    tile_mapping: map[i64]Maybe(string),
    layers: []Map_Layer_Definition,
    spawn_points: []Map_Spawn_Point,
    events: []Map_Event,
}
