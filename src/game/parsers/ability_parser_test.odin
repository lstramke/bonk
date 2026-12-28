#+feature dynamic-literals

package parsers

import "core:slice"
import "core:testing"
import "../../data_loading"
import "../model/abilities"
import "../model/effects"
import "../model/utils"
import "../registry"

@(private="file")
Ability_Doc_Value :: data_loading.DocumentValue

@(private="file")
Ability_Doc_Map :: map[string]Ability_Doc_Value

@(private="file")
Ability_Test_Case :: struct {
    name: string,
    document: data_loading.Document,
    expected: abilities.Ability,
}

@(private="file")
Ability_Error_Test_Case :: struct {
    name: string,
    path: []string,
    replacement: Ability_Doc_Value,
    remove: bool,
    empty_document: bool,
    expected_error: Parse_Error_Type,
    expected_message: string,
}

@(test)
test_parse_ability_supported_types :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    effect_registry := make_ability_test_effect_registry()
    test_assets := utils.Assets{
        visual = utils.Sprite{
            path = utils.Texture_Asset_Path("sprites/test.png"),
        },
    }

    testcases := []Ability_Test_Case{
        {
            name = "regeneration_with_duration_override",
            document = make_regeneration_doc(),
            expected = abilities.Effect_Ability{
                commons = abilities.Ability_Commons{
                    id = "regeneration",
                    name = "Regeneration",
                    cooldown = 10.0,
                },
                effects = slice.clone([]effects.Effect{
                    effects.Heal_Over_Time{
                        id = "heal_over_time",
                        assets = test_assets,
                        amount_per_tick = 10.0,
                        duration = 5.0,
                    },
                }, context.allocator),
            },
        },
        {
            name = "effect_ability_without_overrides",
            document = make_effect_ability_doc(
                "basic_regen",
                "Basic Regen",
                8.0,
                ability_doc_slice(Ability_Doc_Map{"id" = "heal_over_time"}),
            ),
            expected = abilities.Effect_Ability{
                commons = abilities.Ability_Commons{
                    id = "basic_regen",
                    name = "Basic Regen",
                    cooldown = 8.0,
                },
                effects = slice.clone([]effects.Effect{
                    effects.Heal_Over_Time{
                        id = "heal_over_time",
                        assets = test_assets,
                        amount_per_tick = 10.0,
                        duration = 12.0,
                    },
                }, context.allocator),
            },
        },
        {
            name = "effect_ability_multiple_effects",
            document = make_effect_ability_doc(
                "combo_buff",
                "Combo Buff",
                15.0,
                ability_doc_slice(
                    Ability_Doc_Map{
                        "id" = "heal_over_time",
                        "overrides" = Ability_Doc_Map{
                            "amount_per_tick" = f64(25.0),
                            "duration" = f64(4.0),
                        },
                    },
                    Ability_Doc_Map{
                        "id" = "speed_boost",
                        "overrides" = Ability_Doc_Map{
                            "multiplier" = f64(1.75),
                        },
                    },
                ),
            ),
            expected = abilities.Effect_Ability{
                commons = abilities.Ability_Commons{
                    id = "combo_buff",
                    name = "Combo Buff",
                    cooldown = 15.0,
                },
                effects = slice.clone([]effects.Effect{
                    effects.Heal_Over_Time{
                        id = "heal_over_time",
                        assets = test_assets,
                        amount_per_tick = 25.0,
                        duration = 4.0,
                    },
                    effects.Speed_Modifier{
                        id = "speed_boost",
                        assets = test_assets,
                        multiplier = 1.75,
                        duration = 6.0,
                    },
                }, context.allocator),
            },
        },
    }

    for testcase in testcases {
        document := testcase.document
        ability, parse_err := parse_ability(&document, &effect_registry, context.allocator)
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
        testing.expect(t, abilities.ability_equals(ability, testcase.expected), testcase.name)
    }
}

@(test)
test_parse_ability_errors :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    effect_registry := make_ability_test_effect_registry()

    testcases := []Ability_Error_Test_Case{
        {
            name = "empty_document",
            empty_document = true,
            expected_error = .EMPTY_DOCUMENT,
            expected_message = "ability document is empty",
        },
        {
            name = "missing_id",
            path = {"id"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'id' is missing or must be a string",
        },
        {
            name = "missing_name",
            path = {"name"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'name' is missing or must be a string",
        },
        {
            name = "missing_cooldown",
            path = {"cooldown"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'cooldown' is missing or must be a number",
        },
        {
            name = "integer_cooldown",
            path = {"cooldown"},
            replacement = i64(10),
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'cooldown' is missing or must be a number",
        },
        {
            name = "negative_cooldown",
            path = {"cooldown"},
            replacement = f64(-1.0),
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'cooldown' must be non-negative",
        },
        {
            name = "missing_effects",
            path = {"effects"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "ability must define 'effects'",
        },
        {
            name = "empty_effects",
            path = {"effects"},
            replacement = ability_doc_slice(),
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'effects' must be a non-empty sequence",
        },
        {
            name = "non_array_effects",
            path = {"effects"},
            replacement = "heal_over_time",
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'effects' must be a non-empty sequence",
        },
        {
            name = "non_mapping_effect_entry",
            path = {"effects"},
            replacement = ability_doc_slice("heal_over_time"),
            expected_error = .INVALID_FORMAT,
            expected_message = "effect entries must be mappings",
        },
        {
            name = "missing_effect_id",
            path = {"effects"},
            replacement = ability_doc_slice(Ability_Doc_Map{
                "overrides" = Ability_Doc_Map{"duration" = f64(5.0)},
            }),
            expected_error = .INVALID_FORMAT,
            expected_message = "effect entry field 'id' is missing or must be a string",
        },
        {
            name = "unknown_effect_id",
            path = {"effects"},
            replacement = ability_doc_slice(Ability_Doc_Map{"id" = "does_not_exist"}),
            expected_error = .INVALID_FORMAT,
            expected_message = "effect 'does_not_exist' is not registered",
        },
        {
            name = "invalid_overrides_type",
            path = {"effects"},
            replacement = ability_doc_slice(Ability_Doc_Map{
                "id" = "heal_over_time",
                "overrides" = "not_a_mapping",
            }),
            expected_error = .INVALID_FORMAT,
            expected_message = "effect 'overrides' must be a mapping",
        },
    }

    for testcase in testcases {
        document: data_loading.Document
        if !testcase.empty_document {
            document = make_regeneration_doc()
            mutated := mutate_ability_mapping(
                &document.root,
                testcase.path,
                testcase.replacement,
                testcase.remove,
            )
            if !testing.expect(t, mutated, testcase.name) {
                continue
            }
        }

        _, parse_err := parse_ability(&document, &effect_registry, context.allocator)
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
ability_doc_slice :: proc(values: ..Ability_Doc_Value) -> []Ability_Doc_Value {
    return slice.clone(values, context.allocator)
}

@(private="file")
make_ability_test_effect_registry :: proc() -> registry.Effect_Registry {
    effect_registry := registry.create_effect_registry(context.allocator)
    test_assets := utils.Assets{
        visual = utils.Sprite{
            path = utils.Texture_Asset_Path("sprites/test.png"),
        },
    }

    heal_over_time: effects.Effect = effects.Heal_Over_Time{
        id = "heal_over_time",
        assets = test_assets,
        amount_per_tick = 10.0,
        duration = 12.0,
    }
    speed_boost: effects.Effect = effects.Speed_Modifier{
        id = "speed_boost",
        assets = test_assets,
        multiplier = 1.25,
        duration = 6.0,
    }

    registry.register_effect(&effect_registry, &heal_over_time)
    registry.register_effect(&effect_registry, &speed_boost)

    return effect_registry
}

@(private="file")
make_regeneration_doc :: proc() -> data_loading.Document {
    overrides := Ability_Doc_Map{
        "duration" = f64(5.0),
    }
    effect_entry := Ability_Doc_Map{
        "id" = "heal_over_time",
        "overrides" = overrides,
    }
    return make_effect_ability_doc(
        "regeneration",
        "Regeneration",
        10.0,
        ability_doc_slice(effect_entry),
    )
}

@(private="file")
make_effect_ability_doc :: proc(
    id: string,
    name: string,
    cooldown: f64,
    effect_entries: []Ability_Doc_Value,
) -> data_loading.Document {
    return data_loading.Document{
        root = Ability_Doc_Map{
            "id" = id,
            "name" = name,
            "cooldown" = cooldown,
            "effects" = effect_entries,
        },
    }
}

@(private="file")
mutate_ability_mapping :: proc(
    mapping: ^Ability_Doc_Map,
    path: []string,
    replacement: Ability_Doc_Value,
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
    child_map, is_map := child_value.(Ability_Doc_Map)
    if !is_map {
        return false
    }
    if !mutate_ability_mapping(&child_map, path[1:], replacement, remove) {
        return false
    }
    mapping^[key] = child_map
    return true
}
