#+feature dynamic-literals

package parsers

import "core:testing"
import "../../data_loading"
import "../model/roles"

@(private="file")
Role_Doc_Value :: data_loading.DocumentValue

@(private="file")
Role_Doc_Map :: map[string]Role_Doc_Value

@(private="file")
Role_Test_Case :: struct {
    name:     string,
    document: data_loading.Document,
    expected: roles.Role_Definition,
}

@(private="file")
Role_Error_Test_Case :: struct {
    name:             string,
    path:             []string,
    replacement:      Role_Doc_Value,
    remove:           bool,
    empty_document:   bool,
    expected_error:   Parse_Error_Type,
    expected_message: string,
}

@(test)
test_parse_role_supported :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Role_Test_Case{
        {
            name = "tank",
            document = make_tank_role_doc(),
            expected = roles.Role_Definition{
                id = "tank",
                display_name = "Tank",
                description = "Tank focused role.",
                loot_preferences = roles.Role_Loot_Preferences{
                    weapons = roles.Weapon_Loot_Preferences{
                        melee = {physical = 1.5, magic = 1.0},
                        range = {physical = 1.0, magic = 1.0},
                        explosive = {physical = 1.0, magic = 1.0},
                    },
                    armor = {physical = 2.0, magic = 1.0},
                    potions = 1.0,
                },
            },
        },
    }

    for testcase in testcases {
        document := testcase.document
        role, parse_err := parse_role(&document, context.allocator)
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
        testing.expect(t, roles.role_definition_equals(role, testcase.expected), testcase.name)
    }
}

@(test)
test_parse_role_errors :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Role_Error_Test_Case{
        {
            name = "empty_document",
            empty_document = true,
            expected_error = .EMPTY_DOCUMENT,
            expected_message = "role document is empty",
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
            name = "missing_loot_preferences",
            path = {"loot_preferences"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'loot_preferences' is missing or must be a mapping",
        },
        {
            name = "missing_weapon_melee",
            path = {"loot_preferences", "weapons", "melee"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'loot_preferences.weapons.melee' is missing or must be a mapping",
        },
        {
            name = "integer_armor_weight",
            path = {"loot_preferences", "armor", "physical"},
            replacement = i64(2),
            expected_error = .INVALID_FORMAT,
            expected_message = "damage weight 'physical' is missing or must be a floating-point number",
        },
        {
            name = "negative_armor_weight",
            path = {"loot_preferences", "armor", "magic"},
            replacement = f64(-1.0),
            expected_error = .INVALID_FORMAT,
            expected_message = "damage weight 'magic' must be non-negative",
        },
        {
            name = "negative_potions_weight",
            path = {"loot_preferences", "potions"},
            replacement = f64(-0.5),
            expected_error = .INVALID_FORMAT,
            expected_message = "'loot_preferences.potions' must be non-negative",
        },
    }

    for testcase in testcases {
        document: data_loading.Document
        if !testcase.empty_document {
            document = make_tank_role_doc()
            mutated := mutate_role_mapping(
                &document.root,
                testcase.path,
                testcase.replacement,
                testcase.remove,
            )
            if !testing.expect(t, mutated, testcase.name) {
                continue
            }
        }

        _, parse_err := parse_role(&document, context.allocator)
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
make_tank_role_doc :: proc() -> data_loading.Document {
    weapons := Role_Doc_Map{
        "melee" = Role_Doc_Map{"physical" = f64(1.5), "magic" = f64(1.0)},
        "range" = Role_Doc_Map{"physical" = f64(1.0), "magic" = f64(1.0)},
        "explosive" = Role_Doc_Map{"physical" = f64(1.0), "magic" = f64(1.0)},
    }
    armor := Role_Doc_Map{
        "physical" = f64(2.0),
        "magic" = f64(1.0),
    }
    loot := Role_Doc_Map{
        "weapons" = weapons,
        "armor" = armor,
        "potions" = f64(1.0),
    }

    return data_loading.Document{
        root = Role_Doc_Map{
            "id" = "tank",
            "display_name" = "Tank",
            "description" = "Tank focused role.",
            "loot_preferences" = loot,
        },
    }
}

@(private="file")
mutate_role_mapping :: proc(
    mapping: ^Role_Doc_Map,
    path: []string,
    replacement: Role_Doc_Value,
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
    child_map, is_map := child_value.(Role_Doc_Map)
    if !is_map {
        return false
    }
    if !mutate_role_mapping(&child_map, path[1:], replacement, remove) {
        return false
    }
    mapping^[key] = child_map
    return true
}
