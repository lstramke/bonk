package maps

Map_Spawn_Point :: struct {
    id: string,
    position: [2]i64,
}

map_spawn_point_equals :: proc(a, b: Map_Spawn_Point) -> bool {
    return a.id == b.id && a.position == b.position
}
