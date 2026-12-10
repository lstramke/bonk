package parsers

import "base:runtime"
import "core:log"
import "core:strconv"
import "core:strings"
import "../../data_loading"
import "../model/maps"
import "../registry"

parse_map :: proc(
    document: ^data_loading.Document,
    tile_registry: ^registry.Tile_Registry,
    allocator: runtime.Allocator,
) -> (maps.Map_Definition, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("map document is empty")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    name, name_is_ok := required_string(document, "name")
    if !name_is_ok {
        return {}, invalid_format("field 'name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_format("field 'description' is missing or must be a string")
    }

    tile_size_values, tile_size_is_array := required_array(document, "tile_size")
    if !tile_size_is_array {
        return {}, invalid_format("field 'tile_size' is missing or must contain two integers")
    }
    tile_size, tile_size_is_valid := parse_i64_pair(tile_size_values)
    if !tile_size_is_valid || tile_size.x <= 0 || tile_size.y <= 0 {
        return {}, invalid_format("field 'tile_size' must contain two positive integers")
    }

    background, background_is_ok := required_string(document, "background")
    if !background_is_ok {
        return {}, invalid_format("field 'background' is missing or must be a string")
    }

    music_value, has_music := document.root["music"]
    if !has_music {
        return {}, invalid_format("field 'music' is missing")
    }
    music: Maybe(string)
    #partial switch value in music_value {
        case string:
            if len(value) == 0 {
                return {}, invalid_format("field 'music' must be a path or null")
            }
            music = strings.clone(value, allocator)
        case data_loading.Null:
            music = nil
        case:
            return {}, invalid_format("field 'music' must be a path or null")
    }

    tile_mapping_document, is_tile_mapping := required_mapping(document, "tile_mapping")
    if !is_tile_mapping {
        return {}, invalid_format("field 'tile_mapping' is missing or must be a mapping")
    }
    tile_mapping, tile_mapping_err := parse_map_tile_mapping(
        tile_mapping_document,
        tile_registry,
        allocator,
    )
    if tile_mapping_err.type != .NONE {
        return {}, tile_mapping_err
    }

    layer_values, are_layers := required_array(document, "layers")
    if !are_layers || len(layer_values) == 0 {
        return {}, invalid_format("field 'layers' must be a non-empty sequence")
    }

    layers := make([]maps.Map_Layer_Definition, len(layer_values), allocator)
    layer_ids := make(map[string]bool, allocator)
    map_width, map_height: int
    for layer_value, index in layer_values {
        layer_mapping, is_mapping := layer_value.(map[string]data_loading.DocumentValue)
        if !is_mapping {
            return {}, invalid_format("tile layers must be mappings")
        }
        layer, width, height, layer_err := parse_map_layer(
            layer_mapping,
            tile_mapping,
            allocator,
        )
        if layer_err.type != .NONE {
            return {}, layer_err
        }

        if _, exists := layer_ids[layer.id]; exists {
            return {}, invalid_format("layer IDs must be unique")
        }
        layer_ids[layer.id] = true

        if index == 0 {
            map_width = width
            map_height = height
        } else if width != map_width || height != map_height {
            return {}, invalid_format("all tile layers must have the same dimensions")
        }

        layers[index] = layer
    }

    spawn_points, spawn_points_err := parse_spawn_points(document, allocator)
    if spawn_points_err.type != .NONE {
        return {}, spawn_points_err
    }

    events, events_err := parse_map_events(document)
    if events_err.type != .NONE {
        return {}, events_err
    }

    log.debugf("Parsed map '%s'", id)
    return maps.Map_Definition{
        id = strings.clone(id, allocator),
        name = strings.clone(name, allocator),
        description = strings.clone(description, allocator),
        tile_size = tile_size,
        background = strings.clone(background, allocator),
        music = music,
        tile_mapping = tile_mapping,
        layers = layers,
        spawn_points = spawn_points,
        events = events,
    }, {}
}

@(private="file")
parse_map_tile_mapping :: proc(
    mapping: map[string]data_loading.DocumentValue,
    tile_registry: ^registry.Tile_Registry,
    allocator: runtime.Allocator,
) -> (map[i64]Maybe(string), Parse_Error) {
    tile_mapping := make(map[i64]Maybe(string), allocator)

    for key, value in mapping {
        local_id, id_is_valid := strconv.parse_i64(strings.trim_space(key))
        if !id_is_valid || local_id < 0 {
            return nil, invalid_format("tile_mapping keys must be non-negative integer IDs")
        }
        if _, exists := tile_mapping[local_id]; exists {
            return nil, invalid_format("tile_mapping contains duplicate numeric IDs")
        }

        #partial switch tile_value in value {
            case string:
                if local_id == 0 || len(tile_value) == 0 {
                    return nil, invalid_format("tile_mapping ID 0 must be null and other IDs must be tile IDs")
                }
                _, tile_exists := registry.get_tile(tile_registry, tile_value)
                if !tile_exists {
                    return nil, invalid_format(strings.concatenate(
                        {"tile_mapping references unknown tile ID '", tile_value, "'"},
                        allocator,
                    ))
                }
                tile_mapping[local_id] = strings.clone(tile_value, allocator)
            case data_loading.Null:
                if local_id != 0 {
                    return nil, invalid_format("only tile_mapping ID 0 may be null")
                }
                tile_mapping[local_id] = nil
            case:
                return nil, invalid_format("tile_mapping values must be tile IDs or null")
        }
    }

    if _, has_empty_tile := tile_mapping[0]; !has_empty_tile {
        return nil, invalid_format("tile_mapping must map ID 0 to null")
    }

    return tile_mapping, {}
}

@(private="file")
parse_map_layer :: proc(
    layer_mapping: map[string]data_loading.DocumentValue,
    tile_mapping: map[i64]Maybe(string),
    allocator: runtime.Allocator,
) -> (maps.Map_Layer_Definition, int, int, Parse_Error) {
    id, id_is_ok := required_string(layer_mapping, "id")
    if !id_is_ok {
        return {}, 0, 0, invalid_format("tile layer field 'id' is missing or must be a string")
    }

    row_values, rows_are_array := required_array(layer_mapping, "tiles")
    if !rows_are_array || len(row_values) == 0 {
        return {}, 0, 0, invalid_format("tile layer field 'tiles' must be a non-empty sequence")
    }

    tiles := make([][]i64, len(row_values), allocator)
    width := -1
    for row_value, y in row_values {
        cells, row_is_array := row_value.([]data_loading.DocumentValue)
        if !row_is_array || len(cells) == 0 {
            return {}, 0, 0, invalid_format("tile layer rows must be non-empty sequences")
        }

        if width < 0 {
            width = len(cells)
        } else if len(cells) != width {
            return {}, 0, 0, invalid_format("all rows in a tile layer must have the same width")
        }

        tiles[y] = make([]i64, len(cells), allocator)
        for cell_value, x in cells {
            tile_id, is_integer := cell_value.(i64)
            if !is_integer || tile_id < 0 {
                return {}, 0, 0, invalid_format("tile layer cells must be non-negative integer IDs")
            }
            if _, is_mapped := tile_mapping[tile_id]; !is_mapped {
                return {}, 0, 0, invalid_format("tile layer references an unmapped tile ID")
            }
            tiles[y][x] = tile_id
        }
    }

    return maps.Map_Layer_Definition{
        id = strings.clone(id, allocator),
        tiles = tiles,
    }, width, len(row_values), {}
}

@(private="file")
parse_spawn_points :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> ([]maps.Map_Spawn_Point, Parse_Error) {
    spawn_point_values, is_array := required_array(document, "spawn_points")
    if !is_array {
        return nil, invalid_format("field 'spawn_points' is missing or must be a sequence of mappings")
    }

    spawn_points := make([]maps.Map_Spawn_Point, len(spawn_point_values), allocator)
    spawn_point_ids := make(map[string]bool, allocator)
    for spawn_point_value, index in spawn_point_values {
        spawn_point_mapping, is_mapping := spawn_point_value.(map[string]data_loading.DocumentValue)
        if !is_mapping {
            return nil, invalid_format("spawn points must be mappings")
        }

        spawn_point_id, id_is_ok := required_string(spawn_point_mapping, "id")
        if !id_is_ok {
            return nil, invalid_format("spawn point field 'id' is missing or must be a string")
        }
        if _, exists := spawn_point_ids[spawn_point_id]; exists {
            return nil, invalid_format("spawn point IDs must be unique")
        }
        spawn_point_ids[spawn_point_id] = true

        position_values, position_is_array := required_array(spawn_point_mapping, "position")
        if !position_is_array {
            return nil, invalid_format("spawn point field 'position' must contain two integers")
        }
        position, position_is_valid := parse_i64_pair(position_values)
        if !position_is_valid {
            return nil, invalid_format("spawn point field 'position' must contain two integers")
        }

        spawn_points[index] = maps.Map_Spawn_Point{
            id = strings.clone(spawn_point_id, allocator),
            position = position,
        }
    }

    return spawn_points, {}
}
@(private="file")
parse_map_events :: proc(
    document: ^data_loading.Document,
) -> ([]maps.Map_Event, Parse_Error) {
    events_value, has_events := document.root["events"]
    if !has_events {
        return nil, invalid_format("field 'events' is missing")
    }
    if _, is_null := events_value.(data_loading.Null); is_null {
        return nil, {}
    }

    event_values, is_array := events_value.([]data_loading.DocumentValue)
    if !is_array {
        return nil, invalid_format("field 'events' must be a sequence")
    }
    if len(event_values) != 0 {
        return nil, invalid_format("map events are not supported yet")
    }

    return nil, {}
}

@(private="file")
parse_i64_pair :: proc(values: []data_loading.DocumentValue) -> ([2]i64, bool) {
    if len(values) != 2 {
        return {}, false
    }

    first, first_is_integer := values[0].(i64)
    second, second_is_integer := values[1].(i64)
    if !first_is_integer || !second_is_integer {
        return {}, false
    }

    return {first, second}, true
}
