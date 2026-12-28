#+feature dynamic-literals

package parsers

import "core:testing"
import "core:log"
import "../../data_loading"
import "../model/tiles"
import "../model/utils"

@(private)
Tile_Testcase :: struct {
    description: string,
    document: ^data_loading.Document,
    expected: tiles.Tile_Definition,
    expected_error: Parse_Error_Type,
}

@(private)
make_tile_document :: proc(
    values: map[string]data_loading.DocumentValue
) -> ^data_loading.Document {
    document := new(data_loading.Document, context.allocator)
    document^ = data_loading.Document{root = values}
    return document
}

@(test)
test_tile_parser :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    test_sprite := utils.Sprite{
        path = utils.Texture_Asset_Path("sprites/test.png"),
    }
    testcases := []Tile_Testcase{
        {
            description = "tile without events",
            document = make_tile_document({
                "id" = "test_tile",
                "name" = "Test Tile",
                "sprite" = "sprites/test.png",
                "destructible" = true,
                "walkable" = false,
                "events" = data_loading.Null{},
            }),
            expected = tiles.Tile_Definition{
                id = "test_tile",
                name = "Test Tile",
                sprite = test_sprite,
                destructible = true,
                walkable = false,
            },
            expected_error = .NONE,
        },
        {
            description = "tile with event",
            document = make_tile_document({
                "id" = "lootbox",
                "name" = "Lootbox Block",
                "sprite" = "sprites/lootbox.png",
                "destructible" = false,
                "walkable" = true,
                "events" = []data_loading.DocumentValue{
                    {
                        "trigger" = "hit_from_below",
                        "action" = "drop_item",
                        "cooldown" = f64(8),
                        "event_sprite" = "sprites/lootbox_empty.png",
                    },
                },
            }),
            expected = tiles.Tile_Definition{
                id = "lootbox",
                name = "Lootbox Block",
                sprite = utils.Sprite{
                    path = utils.Texture_Asset_Path("sprites/lootbox.png"),
                },
                destructible = false,
                walkable = true,
                events = []tiles.Tile_Event{
                    {
                        trigger = .HIT_FROM_BELOW,
                        action = .DROP_ITEM,
                        cooldown = 8,
                        event_sprite = utils.Sprite{
                            path = utils.Texture_Asset_Path("sprites/lootbox_empty.png"),
                        },
                    },
                },
            },
            expected_error = .NONE,
        },
        {
            description = "empty tile document",
            document = make_tile_document({}),
            expected_error = .EMPTY_DOCUMENT,
        },
        {
            description = "tile missing events",
            document = make_tile_document({
                "id" = "test_tile",
                "name" = "Test Tile",
                "sprite" = "sprites/test.png",
                "destructible" = true,
                "walkable" = true,
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "tile with invalid events value",
            document = make_tile_document({
                "id" = "test_tile",
                "name" = "Test Tile",
                "sprite" = "sprites/test.png",
                "destructible" = true,
                "walkable" = true,
                "events" = "not a sequence",
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "tile with unsupported event trigger",
            document = make_tile_document({
                "id" = "test_tile",
                "name" = "Test Tile",
                "sprite" = "sprites/test.png",
                "destructible" = true,
                "walkable" = true,
                "events" = []data_loading.DocumentValue{
                    {
                        "trigger" = "unknown",
                        "action" = "drop_item",
                        "cooldown" = f64(1),
                    },
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
    }

    for testcase in testcases {
        tile, parse_error := parse_tile(testcase.document, context.allocator)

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
                tiles.tile_definition_equals(tile, testcase.expected),
                testcase.description,
            )
        }
    }
}
