#+feature dynamic-literals

package parsers

import "core:testing"
import "core:log"
import "../../data_loading"
import "../model/armor"
import "../model/utils"

@(private="file")
Armor_Testcase :: struct {
    description: string,
    document: ^data_loading.Document,
    expected: armor.Armor_Definition,
    expected_error: Parse_Error_Type,
}

@(private="file")
make_armor_document :: proc(
    root: map[string]data_loading.DocumentValue,
) -> ^data_loading.Document {
    document := new(data_loading.Document, context.allocator)
    document.root = root
    return document
}

@(test)
test_armor_parser :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Armor_Testcase{
        {
            description = "valid armor",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "head",
                "stats" = map[string]data_loading.DocumentValue{
                    "armor" = map[string]data_loading.DocumentValue{
                        "physical" = f64(25),
                        "magic" = f64(0),
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "sprite" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected = armor.Armor_Definition{
                id = "iron_helmet",
                display_name = "Iron Helmet",
                description = "A sturdy helmet.",
                type = .HEAD,
                stats = {
                    physical = 25,
                    magic = 0,
                },
                assets = utils.Sprite{
                    path = utils.Texture_Asset_Path("sprites/items/armor/iron_helmet.png"),
                },
            },
            expected_error = .NONE,
        },
        {
            description = "empty document",
            document = make_armor_document({}),
            expected_error = .EMPTY_DOCUMENT,
        },
        {
            description = "unsupported armor type",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "hands",
                "stats" = map[string]data_loading.DocumentValue{
                    "armor" = map[string]data_loading.DocumentValue{
                        "physical" = f64(25),
                        "magic" = f64(0),
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "sprite" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "stats must be a mapping",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "head",
                "stats" = "not a mapping",
                "assets" = map[string]data_loading.DocumentValue{
                    "sprite" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "armor values must be floats",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "head",
                "stats" = map[string]data_loading.DocumentValue{
                    "armor" = map[string]data_loading.DocumentValue{
                        "physical" = i64(25),
                        "magic" = f64(0),
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "sprite" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "missing magic armor value",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "head",
                "stats" = map[string]data_loading.DocumentValue{
                    "armor" = map[string]data_loading.DocumentValue{
                        "physical" = f64(25),
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "sprite" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "false assets key",
            document = make_armor_document({
                "id" = "iron_helmet",
                "display_name" = "Iron Helmet",
                "description" = "A sturdy helmet.",
                "type" = "head",
                "stats" = map[string]data_loading.DocumentValue{
                    "armor" = map[string]data_loading.DocumentValue{
                        "physical" = f64(25),
                        "magic" = f64(0),
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "spritesheet" = "sprites/items/armor/iron_helmet.png",
                },
            }),
            expected_error = .INVALID_FORMAT,
        },
    }

    for testcase in testcases {
        armor_definition, parse_error := parse_armor(
            testcase.document,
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
                armor.armor_definition_equals(armor_definition, testcase.expected),
                testcase.description,
            )
        }
    }
}
