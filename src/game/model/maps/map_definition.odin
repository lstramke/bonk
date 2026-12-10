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

map_definition_equals :: proc(a, b: Map_Definition) -> bool {
    if a.id != b.id ||
        a.name != b.name ||
        a.description != b.description ||
        a.tile_size != b.tile_size ||
        a.background != b.background {
        return false
    }

    if !map_optional_string_equals(a.music, b.music) {
        return false
    }

    if len(a.tile_mapping) != len(b.tile_mapping) ||
        len(a.layers) != len(b.layers) ||
        len(a.spawn_points) != len(b.spawn_points) ||
        len(a.events) != len(b.events) {
        return false
    }

    for local_id, tile_id in a.tile_mapping {
        other_tile_id, exists := b.tile_mapping[local_id]
        if !exists || !map_optional_string_equals(tile_id, other_tile_id) {
            return false
        }
    }

    for i in 0 ..< len(a.layers) {
        if !map_layer_definition_equals(a.layers[i], b.layers[i]) {
            return false
        }
    }

    for i in 0 ..< len(a.spawn_points) {
        if !map_spawn_point_equals(a.spawn_points[i], b.spawn_points[i]) {
            return false
        }
    }

    for i in 0 ..< len(a.events) {
        if !map_event_equals(a.events[i], b.events[i]) {
            return false
        }
    }

    return true
}

@(private="file")
map_optional_string_equals :: proc(a, b: Maybe(string)) -> bool {
    a_value, a_is_some := a.?
    b_value, b_is_some := b.?
    if a_is_some != b_is_some {
        return false
    }
    return !a_is_some || a_value == b_value
}
