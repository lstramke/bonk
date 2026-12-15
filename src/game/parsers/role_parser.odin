package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/roles"

parse_role :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (roles.Role_Definition, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("role document is empty")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok || len(id) == 0 {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    display_name, display_name_is_ok := required_string(document, "display_name")
    if !display_name_is_ok || len(display_name) == 0 {
        return {}, invalid_format("field 'display_name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_format("field 'description' is missing or must be a string")
    }

    loot_mapping, loot_is_ok := required_mapping(document, "loot_preferences")
    if !loot_is_ok {
        return {}, invalid_format("field 'loot_preferences' is missing or must be a mapping")
    }

    loot_preferences, loot_err := parse_role_loot_preferences(loot_mapping)
    if loot_err.type != .NONE {
        return {}, loot_err
    }

    log.debugf("Parsed role '%s'", id)
    return roles.Role_Definition{
        id = strings.clone(id, allocator),
        display_name = strings.clone(display_name, allocator),
        description = strings.clone(description, allocator),
        loot_preferences = loot_preferences,
    }, {}
}

@(private="file")
parse_role_loot_preferences :: proc(
    loot_mapping: map[string]data_loading.DocumentValue,
) -> (roles.Role_Loot_Preferences, Parse_Error) {
    weapons_mapping, weapons_is_ok := required_mapping(loot_mapping, "weapons")
    if !weapons_is_ok {
        return {}, invalid_format("'loot_preferences.weapons' is missing or must be a mapping")
    }

    weapon_prefs, weapons_err := parse_weapon_loot_preferences(weapons_mapping)
    if weapons_err.type != .NONE {
        return {}, weapons_err
    }

    armor_mapping, armor_is_ok := required_mapping(loot_mapping, "armor")
    if !armor_is_ok {
        return {}, invalid_format("'loot_preferences.armor' is missing or must be a mapping")
    }

    armor_weights, armor_err := parse_damage_type_weights(armor_mapping)
    if armor_err.type != .NONE {
        return {}, armor_err
    }

    potions, potions_is_ok := required_f64(loot_mapping, "potions")
    if !potions_is_ok {
        return {}, invalid_format("'loot_preferences.potions' is missing or must be a floating-point number")
    }
    if potions < 0 {
        return {}, invalid_format("'loot_preferences.potions' must be non-negative")
    }

    return roles.Role_Loot_Preferences{
        weapons = weapon_prefs,
        armor = armor_weights,
        potions = potions,
    }, {}
}

@(private="file")
parse_weapon_loot_preferences :: proc(
    weapons_mapping: map[string]data_loading.DocumentValue,
) -> (roles.Weapon_Loot_Preferences, Parse_Error) {
    melee_mapping, melee_is_ok := required_mapping(weapons_mapping, "melee")
    if !melee_is_ok {
        return {}, invalid_format("'loot_preferences.weapons.melee' is missing or must be a mapping")
    }
    melee, melee_err := parse_damage_type_weights(melee_mapping)
    if melee_err.type != .NONE {
        return {}, melee_err
    }

    range_mapping, range_is_ok := required_mapping(weapons_mapping, "range")
    if !range_is_ok {
        return {}, invalid_format("'loot_preferences.weapons.range' is missing or must be a mapping")
    }
    range, range_err := parse_damage_type_weights(range_mapping)
    if range_err.type != .NONE {
        return {}, range_err
    }

    explosive_mapping, explosive_is_ok := required_mapping(weapons_mapping, "explosive")
    if !explosive_is_ok {
        return {}, invalid_format("'loot_preferences.weapons.explosive' is missing or must be a mapping")
    }
    explosive, explosive_err := parse_damage_type_weights(explosive_mapping)
    if explosive_err.type != .NONE {
        return {}, explosive_err
    }

    return roles.Weapon_Loot_Preferences{
        melee = melee,
        range = range,
        explosive = explosive,
    }, {}
}

@(private="file")
parse_damage_type_weights :: proc(
    mapping: map[string]data_loading.DocumentValue,
) -> (roles.Damage_Type_Weights, Parse_Error) {
    physical, physical_is_ok := required_f64(mapping, "physical")
    if !physical_is_ok {
        return {}, invalid_format("damage weight 'physical' is missing or must be a floating-point number")
    }
    if physical < 0 {
        return {}, invalid_format("damage weight 'physical' must be non-negative")
    }

    magic, magic_is_ok := required_f64(mapping, "magic")
    if !magic_is_ok {
        return {}, invalid_format("damage weight 'magic' is missing or must be a floating-point number")
    }
    if magic < 0 {
        return {}, invalid_format("damage weight 'magic' must be non-negative")
    }

    return roles.Damage_Type_Weights{
        physical = physical,
        magic = magic,
    }, {}
}
