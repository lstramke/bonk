#+feature dynamic-literals

package parsers

import "core:slice"
import "core:testing"
import "../../data_loading"
import "../model/abilities"
import "../model/armor"
import "../model/characters"
import "../model/roles"
import "../model/utils"
import "../registry"

@(private="file")
Char_Doc_Value :: data_loading.DocumentValue

@(private="file")
Char_Doc_Map :: map[string]Char_Doc_Value

@(private="file")
Character_Test_Case :: struct {
    name:     string,
    document: data_loading.Document,
    expected: characters.Character_Definition,
}

@(private="file")
Character_Error_Test_Case :: struct {
    name:             string,
    path:             []string,
    replacement:      Char_Doc_Value,
    remove:           bool,
    empty_document:   bool,
    expected_error:   Parse_Error_Type,
    expected_message: string,
}

@(test)
test_parse_character_supported :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    role_registry := make_character_test_role_registry()
    ability_registry := make_character_test_ability_registry()

    testcases := []Character_Test_Case{
        {
            name = "frank_definition",
            document = make_frank_character_doc(),
            expected = characters.Character_Definition{
                id = "frank",
                display_name = "Frank",
                description = "Tank/Slow/HighHealth/Halloween/Scary",
                role_id = "tank",
                stats = characters.Character_Stats{
                    movement_speed = 140.0,
                    health = 150.0,
                    health_regeneration = 0.0,
                    armor = armor.Armor_Stats{physical = 20.0, magic = 10.0},
                    damage_modifiers = utils.Damage_Modifiers{
                        melee = {physical = 2.0, magic = 0.5},
                        range = {physical = 0.75, magic = 0.25},
                        explosive = {physical = 1.0, magic = 0.75},
                    },
                },
                abilities = characters.Character_Abilities{
                    active_id = "regeneration",
                    passive_ids = nil,
                },
                equipment = characters.Character_Equipment{
                    starting_items = nil,
                },
                collision = characters.Character_Collision{
                    width = 32,
                    height = 64,
                    crouch_height = 40,
                    pivot = {16, 64},
                },
                assets = characters.Character_Assets{
                    frame_size = {32, 32},
                    scale = 1.0,
                    pivot = {16, 64},
                    icon = nil,
                    portrait = nil,
                    assets = utils.Assets{
                        visual = utils.Spritesheet{
                            path = "sprites/characters/frank.png",
                            animations = map[string]utils.Animation{
                                "run" = {},
                                "crouch" = {},
                                "death" = {},
                            },
                        },
                        audio = utils.Audio{clips = map[string]string{}},
                    },
                },
            },
        },
        {
            name = "character_with_optional_assets_and_structured_animations",
            document = make_full_assets_character_doc(),
            expected = characters.Character_Definition{
                id = "brawler",
                display_name = "Brawler",
                description = "Character with optional assets and frame animations.",
                role_id = "tank",
                stats = characters.Character_Stats{
                    movement_speed = 180.0,
                    health = 120.0,
                    health_regeneration = 1.5,
                    armor = armor.Armor_Stats{physical = 15.0, magic = 5.0},
                    damage_modifiers = utils.Damage_Modifiers{
                        melee = {physical = 1.75, magic = 1.0},
                        range = {physical = 1.0, magic = 1.0},
                        explosive = {physical = 1.0, magic = 1.0},
                    },
                },
                abilities = characters.Character_Abilities{
                    active_id = "regeneration",
                    passive_ids = slice.clone([]string{"iron_skin"}, context.allocator),
                },
                equipment = characters.Character_Equipment{
                    starting_items = slice.clone([]string{"sword"}, context.allocator),
                },
                collision = characters.Character_Collision{
                    width = 32,
                    height = 64,
                    crouch_height = 40,
                    pivot = {16, 64},
                },
                assets = characters.Character_Assets{
                    frame_size = {32, 64},
                    scale = 1.5,
                    pivot = {16, 64},
                    icon = "sprites/ui/brawler_icon.png",
                    portrait = "sprites/ui/brawler_portrait.png",
                    assets = utils.Assets{
                        visual = utils.Spritesheet{
                            path = "sprites/characters/brawler.png",
                            animations = map[string]utils.Animation{
                                "run" = {
                                    frames = slice.clone([]int{0, 1, 2, 3}, context.allocator),
                                    fps = 12,
                                },
                            },
                        },
                        audio = utils.Audio{
                            clips = map[string]string{
                                "hurt" = "sounds/characters/brawler_hurt.wav",
                            },
                        },
                    },
                },
            },
        },
    }

    for testcase in testcases {
        document := testcase.document
        character, parse_err := parse_character(
            &document,
            &role_registry,
            &ability_registry,
            context.allocator,
        )
        if !testing.expectf(
            t,
            parse_err.type == .NONE,
            "%s: unexpected parse error %v (%s)",
            testcase.name,
            parse_err.type,
            parse_err.message,
        ) {
            continue
        }
        testing.expect(
            t,
            characters.character_definition_equals(character, testcase.expected),
            testcase.name,
        )
    }
}

@(test)
test_parse_character_errors :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    role_registry := make_character_test_role_registry()
    ability_registry := make_character_test_ability_registry()

    testcases := []Character_Error_Test_Case{
        {
            name = "empty_document",
            empty_document = true,
            expected_error = .EMPTY_DOCUMENT,
            expected_message = "character document is empty",
        },
        {
            name = "missing_id",
            path = {"id"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'id' is missing or must be a string",
        },
        {
            name = "missing_display_name",
            path = {"display_name"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'display_name' is missing or must be a string",
        },
        {
            name = "missing_description",
            path = {"description"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'description' is missing or must be a string",
        },
        {
            name = "missing_role_id",
            path = {"role_id"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'role_id' is missing or must be a string",
        },
        {
            name = "unknown_role_id",
            path = {"role_id"},
            replacement = "nonexistent_role",
            expected_error = .INVALID_FORMAT,
            expected_message = "role 'nonexistent_role' is not registered",
        },
        {
            name = "missing_stats",
            path = {"stats"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'stats' is missing or must be a mapping",
        },
        {
            name = "integer_health",
            path = {"stats", "health"},
            replacement = i64(150),
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.health' is missing or must be a positive floating-point number",
        },
        {
            name = "negative_damage_modifier",
            path = {"stats", "damage_modifiers", "melee", "physical"},
            replacement = f64(-0.5),
            expected_error = .INVALID_FORMAT,
            expected_message = "damage modifier 'physical' is missing or must be a non-negative floating-point number",
        },
        {
            name = "unknown_active_ability",
            path = {"abilities", "active", "id"},
            replacement = "unknown_ability",
            expected_error = .INVALID_FORMAT,
            expected_message = "ability 'unknown_ability' is not registered",
        },
        {
            name = "invalid_passive_abilities",
            path = {"abilities", "passive"},
            replacement = "not_a_sequence",
            expected_error = .INVALID_FORMAT,
            expected_message = "'abilities.passive' must be a sequence of strings",
        },
        {
            name = "invalid_starting_items",
            path = {"equipment", "starting_items"},
            replacement = char_doc_slice(i64(42)),
            expected_error = .INVALID_FORMAT,
            expected_message = "'equipment.starting_items' entries must be non-empty strings",
        },
        {
            name = "crouch_height_exceeds_height",
            path = {"collision", "crouch_height"},
            replacement = i64(80),
            expected_error = .INVALID_FORMAT,
            expected_message = "'collision.crouch_height' must be a positive integer not exceeding 'height'",
        },
        {
            name = "invalid_frame_size",
            path = {"assets", "frame_size"},
            replacement = char_doc_slice(i64(0), i64(32)),
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.frame_size' must contain two positive integers",
        },
        {
            name = "non_positive_scale",
            path = {"assets", "scale"},
            replacement = f64(0.0),
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.scale' is missing or must be a positive floating-point number",
        },
        {
            name = "invalid_icon_type",
            path = {"assets", "icon"},
            replacement = i64(123),
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.icon' must be a path or null",
        },
        {
            name = "empty_animations",
            path = {"assets", "animations"},
            replacement = Char_Doc_Map{},
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.animations' is missing or must be a non-empty mapping",
        },
        {
            name = "invalid_audio_clip_type",
            path = {"assets", "audio", "hurt"},
            replacement = i64(99),
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.audio' clip paths must be strings or null",
        },
    }

    for testcase in testcases {
        document: data_loading.Document
        if !testcase.empty_document {
            document = make_frank_character_doc()
            mutated := mutate_char_mapping(
                &document.root,
                testcase.path,
                testcase.replacement,
                testcase.remove,
            )
            if !testing.expect(t, mutated, testcase.name) {
                continue
            }
        }

        _, parse_err := parse_character(
            &document,
            &role_registry,
            &ability_registry,
            context.allocator,
        )
        testing.expectf(
            t,
            parse_err.type == testcase.expected_error,
            "%s: expected error %v, got %v",
            testcase.name,
            testcase.expected_error,
            parse_err.type,
        )
        testing.expectf(
            t,
            parse_err.message == testcase.expected_message,
            "%s: expected message '%s', got '%s'",
            testcase.name,
            testcase.expected_message,
            parse_err.message,
        )
    }
}

@(private="file")
char_doc_slice :: proc(values: ..Char_Doc_Value) -> []Char_Doc_Value {
    return slice.clone(values, context.allocator)
}

@(private="file")
make_character_test_role_registry :: proc() -> registry.Role_Registry {
    role_registry := registry.create_role_registry(context.allocator)
    tank := roles.Role_Definition{
        id = "tank",
        display_name = "Tank",
        description = "Tank focused role.",
    }
    registry.register_role(&role_registry, &tank)
    return role_registry
}

@(private="file")
make_character_test_ability_registry :: proc() -> registry.Ability_Registry {
    ability_registry := registry.create_ability_registry(context.allocator)
    regen: abilities.Ability = abilities.Effect_Ability{
        commons = abilities.Ability_Commons{
            id = "regeneration",
            name = "Regeneration",
            cooldown = 10.0,
        },
    }
    registry.register_ability(&ability_registry, &regen)
    return ability_registry
}

@(private="file")
make_frank_character_doc :: proc() -> data_loading.Document {
    damage_modifiers := Char_Doc_Map{
        "melee" = Char_Doc_Map{"physical" = f64(2.0), "magic" = f64(0.5)},
        "range" = Char_Doc_Map{"physical" = f64(0.75), "magic" = f64(0.25)},
        "explosive" = Char_Doc_Map{"physical" = f64(1.0), "magic" = f64(0.75)},
    }
    stats := Char_Doc_Map{
        "movement_speed" = f64(140.0),
        "health" = f64(150.0),
        "health_regeneration" = f64(0.0),
        "armor" = Char_Doc_Map{"physical" = f64(20.0), "magic" = f64(10.0)},
        "damage_modifiers" = damage_modifiers,
    }
    abilities_map := Char_Doc_Map{
        "active" = Char_Doc_Map{"id" = "regeneration"},
        "passive" = data_loading.Null{},
    }
    collision := Char_Doc_Map{
        "width" = i64(32),
        "height" = i64(64),
        "crouch_height" = i64(40),
        "pivot" = char_doc_slice(i64(16), i64(64)),
    }
    assets := Char_Doc_Map{
        "sprite_sheet" = "sprites/characters/frank.png",
        "frame_size" = char_doc_slice(i64(32), i64(32)),
        "scale" = f64(1.0),
        "pivot" = char_doc_slice(i64(16), i64(64)),
        "icon" = data_loading.Null{},
        "portrait" = data_loading.Null{},
        "animations" = Char_Doc_Map{
            "run" = "run",
            "crouch" = "crouch",
            "death" = "death",
        },
        "audio" = Char_Doc_Map{
            "footsteps" = data_loading.Null{},
            "hurt" = data_loading.Null{},
            "death" = data_loading.Null{},
        },
    }

    return data_loading.Document{
        root = Char_Doc_Map{
            "id" = "frank",
            "display_name" = "Frank",
            "description" = "Tank/Slow/HighHealth/Halloween/Scary",
            "role_id" = "tank",
            "stats" = stats,
            "abilities" = abilities_map,
            "equipment" = Char_Doc_Map{"starting_items" = data_loading.Null{}},
            "collision" = collision,
            "assets" = assets,
        },
    }
}

@(private="file")
make_full_assets_character_doc :: proc() -> data_loading.Document {
    damage_modifiers := Char_Doc_Map{
        "melee" = Char_Doc_Map{"physical" = f64(1.75), "magic" = f64(1.0)},
        "range" = Char_Doc_Map{"physical" = f64(1.0), "magic" = f64(1.0)},
        "explosive" = Char_Doc_Map{"physical" = f64(1.0), "magic" = f64(1.0)},
    }
    stats := Char_Doc_Map{
        "movement_speed" = f64(180.0),
        "health" = f64(120.0),
        "health_regeneration" = f64(1.5),
        "armor" = Char_Doc_Map{"physical" = f64(15.0), "magic" = f64(5.0)},
        "damage_modifiers" = damage_modifiers,
    }
    collision := Char_Doc_Map{
        "width" = i64(32),
        "height" = i64(64),
        "crouch_height" = i64(40),
        "pivot" = char_doc_slice(i64(16), i64(64)),
    }
    run_anim := Char_Doc_Map{
        "frames" = char_doc_slice(i64(0), i64(1), i64(2), i64(3)),
        "fps" = i64(12),
    }
    assets := Char_Doc_Map{
        "sprite_sheet" = "sprites/characters/brawler.png",
        "frame_size" = char_doc_slice(i64(32), i64(64)),
        "scale" = f64(1.5),
        "pivot" = char_doc_slice(i64(16), i64(64)),
        "icon" = "sprites/ui/brawler_icon.png",
        "portrait" = "sprites/ui/brawler_portrait.png",
        "animations" = Char_Doc_Map{"run" = run_anim},
        "audio" = Char_Doc_Map{
            "footsteps" = data_loading.Null{},
            "hurt" = "sounds/characters/brawler_hurt.wav",
        },
    }

    return data_loading.Document{
        root = Char_Doc_Map{
            "id" = "brawler",
            "display_name" = "Brawler",
            "description" = "Character with optional assets and frame animations.",
            "role_id" = "tank",
            "stats" = stats,
            "abilities" = Char_Doc_Map{
                "active" = Char_Doc_Map{"id" = "regeneration"},
                "passive" = char_doc_slice("iron_skin"),
            },
            "equipment" = Char_Doc_Map{
                "starting_items" = char_doc_slice("sword"),
            },
            "collision" = collision,
            "assets" = assets,
        },
    }
}

@(private="file")
mutate_char_mapping :: proc(
    mapping: ^Char_Doc_Map,
    path: []string,
    replacement: Char_Doc_Value,
    remove: bool,
) -> bool {
    if len(path) == 0 {
        return true
    }

    key := path[0]
    if len(path) == 1 {
        if remove {
            delete_key(mapping, key)
        } else {
            mapping^[key] = replacement
        }
        return true
    }

    child_value, exists := mapping^[key]
    if !exists {
        return false
    }
    child_map, is_map := child_value.(Char_Doc_Map)
    if !is_map {
        return false
    }
    if !mutate_char_mapping(&child_map, path[1:], replacement, remove) {
        return false
    }
    mapping^[key] = child_map
    return true
}
