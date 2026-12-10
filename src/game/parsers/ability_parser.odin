package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/abilities"
import "../registry"

parse_ability :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (abilities.Ability, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("ability document is empty")
    }

    commons, commons_err := parse_ability_commons(document, allocator)
    if commons_err.type != .NONE {
        return {}, commons_err
    }

    if _, has_effects := document.root["effects"]; has_effects {
        effect_values, effects_ok := required_array(document, "effects")
        if !effects_ok || len(effect_values) == 0 {
            return {}, invalid_format("field 'effects' must be a non-empty sequence")
        }

        return parse_effect_ability(effect_values, commons, effect_registry, allocator)
    }

    return {}, invalid_format("ability must define 'effects'")
}

@(private="file")
parse_ability_commons :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (abilities.Ability_Commons, Parse_Error) {
    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    name, name_is_ok := required_string(document, "name")
    if !name_is_ok {
        return {}, invalid_format("field 'name' is missing or must be a string")
    }

    cooldown, cooldown_is_ok := required_f64(document, "cooldown")
    if !cooldown_is_ok {
        return {}, invalid_format("field 'cooldown' is missing or must be a number")
    }
    if cooldown < 0 {
        return {}, invalid_format("field 'cooldown' must be non-negative")
    }

    return abilities.Ability_Commons{
        id = strings.clone(id, allocator),
        name = strings.clone(name, allocator),
        cooldown = cooldown,
    }, {}
}

@(private="file")
parse_effect_ability :: proc(
    effect_values: []data_loading.DocumentValue,
    commons: abilities.Ability_Commons,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (abilities.Ability, Parse_Error) {
    ability_effects, effects_err := parse_effect_references(
        effect_values,
        effect_registry,
        allocator,
    )
    if effects_err.type != .NONE {
        return {}, effects_err
    }

    log.debugf("Parsed ability '%s' (type: effect)", commons.id)
    return abilities.Effect_Ability{
        commons = commons,
        effects = ability_effects,
    }, {}
}
