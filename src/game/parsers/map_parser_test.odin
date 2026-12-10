#+feature dynamic-literals

package parsers

import "core:testing"
import "core:log"
import "../../data_loading"
import "../model/maps"
import "../model/tiles"
import "../registry"

@(private)
Map_Testcase :: struct {
    description: string,
    document: ^data_loading.Document,
    tile_registry: ^registry.Tile_Registry,
    expected: maps.Map_Definition,
    expected_error: Parse_Error_Type,
}

@(private)
make_map_document :: proc(
    values: map[string]data_loading.DocumentValue
) -> ^data_loading.Document {
    document := new(data_loading.Document, context.allocator)
    document^ = data_loading.Document{root = values}
    return document
}

@(test)
test_map_parser :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    tile_registry := registry.create_tile_registry(context.allocator)
    test_tile := tiles.Tile_Definition{id = "test_tile"}
    registry.register_tile(&tile_registry, &test_tile)

    testcases := []Map_Testcase{
        {
            description = "map with null music and events",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = data_loading.Null{},
                "tile_mapping" = map[string]data_loading.DocumentValue{
                    "0" = data_loading.Null{},
                    "1" = "test_tile",
                },
                "layers" = []data_loading.DocumentValue{
                    {
                        "id" = "terrain",
                        "tiles" = []data_loading.DocumentValue{
                            []data_loading.DocumentValue{i64(0), i64(1)},
                        },
                    },
                },
                "spawn_points" = []data_loading.DocumentValue{
                    {
                        "id" = "player_1",
                        "position" = []data_loading.DocumentValue{i64(32), i64(48)},
                    },
                },
                "events" = data_loading.Null{},
            }),
            tile_registry = &tile_registry,
            expected = maps.Map_Definition{
                id = "test_map",
                name = "Test Map",
                description = "A test map.",
                tile_size = {16, 16},
                background = "sprites/backgrounds/test.png",
                tile_mapping = map[i64]Maybe(string){
                    0 = nil,
                    1 = "test_tile",
                },
                layers = []maps.Map_Layer_Definition{
                    {
                        id = "terrain",
                        tiles = [][]i64{[]i64{0, 1}},
                    },
                },
                spawn_points = []maps.Map_Spawn_Point{
                    {
                        id = "player_1",
                        position = [2]i64{32, 48},
                    },
                },
            },
            expected_error = .NONE,
        },
        {
            description = "map with music and empty events",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = "music/test.ogg",
                "tile_mapping" = map[string]data_loading.DocumentValue{
                    "0" = data_loading.Null{},
                    "1" = "test_tile",
                },
                "layers" = []data_loading.DocumentValue{
                    {
                        "id" = "terrain",
                        "tiles" = []data_loading.DocumentValue{
                            []data_loading.DocumentValue{i64(0), i64(1)},
                        },
                    },
                },
                "spawn_points" = []data_loading.DocumentValue{
                    {
                        "id" = "player_1",
                        "position" = []data_loading.DocumentValue{i64(32), i64(48)},
                    },
                },
                "events" = []data_loading.DocumentValue{},
            }),
            tile_registry = &tile_registry,
            expected = maps.Map_Definition{
                id = "test_map",
                name = "Test Map",
                description = "A test map.",
                tile_size = {16, 16},
                background = "sprites/backgrounds/test.png",
                music = "music/test.ogg",
                tile_mapping = map[i64]Maybe(string){
                    0 = nil,
                    1 = "test_tile",
                },
                layers = []maps.Map_Layer_Definition{
                    {
                        id = "terrain",
                        tiles = [][]i64{[]i64{0, 1}},
                    },
                },
                spawn_points = []maps.Map_Spawn_Point{
                    {
                        id = "player_1",
                        position = [2]i64{32, 48},
                    },
                },
            },
            expected_error = .NONE,
        },
        {
            description = "empty map document",
            document = make_map_document({}),
            tile_registry = &tile_registry,
            expected_error = .EMPTY_DOCUMENT,
        },
        {
            description = "invalid music value",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = i64(1),
            }),
            tile_registry = &tile_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "unknown tile ID",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = data_loading.Null{},
                "tile_mapping" = map[string]data_loading.DocumentValue{
                    "0" = data_loading.Null{},
                    "1" = "missing_tile",
                },
            }),
            tile_registry = &tile_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "layers with different dimensions",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = data_loading.Null{},
                "tile_mapping" = map[string]data_loading.DocumentValue{
                    "0" = data_loading.Null{},
                    "1" = "test_tile",
                },
                "layers" = []data_loading.DocumentValue{
                    {
                        "id" = "terrain",
                        "tiles" = []data_loading.DocumentValue{
                            []data_loading.DocumentValue{i64(0), i64(1)},
                        },
                    },
                    {
                        "id" = "interactives",
                        "tiles" = []data_loading.DocumentValue{
                            []data_loading.DocumentValue{i64(0)},
                        },
                    },
                },
                "spawn_points" = []data_loading.DocumentValue{
                    {
                        "id" = "player_1",
                        "position" = []data_loading.DocumentValue{i64(32), i64(48)},
                    },
                },
                "events" = data_loading.Null{},
            }),
            tile_registry = &tile_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "invalid spawn points value",
            document = make_map_document({
                "id" = "test_map",
                "name" = "Test Map",
                "description" = "A test map.",
                "tile_size" = []data_loading.DocumentValue{i64(16), i64(16)},
                "background" = "sprites/backgrounds/test.png",
                "music" = data_loading.Null{},
                "tile_mapping" = map[string]data_loading.DocumentValue{
                    "0" = data_loading.Null{},
                    "1" = "test_tile",
                },
                "layers" = []data_loading.DocumentValue{
                    {
                        "id" = "terrain",
                        "tiles" = []data_loading.DocumentValue{
                            []data_loading.DocumentValue{i64(0), i64(1)},
                        },
                    },
                },
                "spawn_points" = "not a sequence",
                "events" = data_loading.Null{},
            }),
            tile_registry = &tile_registry,
            expected_error = .INVALID_FORMAT,
        },
    }

    for testcase in testcases {
        map_definition, parse_error := parse_map(
            testcase.document,
            testcase.tile_registry,
            context.allocator,
        )

        if !testing.expect_value(t, parse_error.type, testcase.expected_error) {
            log.errorf(
                "%s: unexpected error: %s",
                testcase.description,
                parse_error.message,
            )
            continue
        }

        if testcase.expected_error == .NONE {
            testing.expect(
                t,
                maps.map_definition_equals(map_definition, testcase.expected),
                testcase.description,
            )
        }
    }
}
