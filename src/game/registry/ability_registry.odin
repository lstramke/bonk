package registry

import "base:runtime"
import "core:log"
import "../model/abilities"

Ability_Registry :: struct {
    definitions: map[string]abilities.Ability,
}

create_ability_registry :: proc(allocator: runtime.Allocator) -> Ability_Registry {
    return Ability_Registry{
        definitions = make(map[string]abilities.Ability, allocator),
    }
}

register_ability :: proc(
    registry: ^Ability_Registry,
    ability: ^abilities.Ability,
) -> bool {
    id := abilities.get_ability_id(ability)

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Ability '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = ability^

    log.infof("Registered ability '%s'", id)
    return true
}

get_ability :: proc(
    registry: ^Ability_Registry,
    id: string,
) -> (abilities.Ability, bool) {
    ability, exists := registry.definitions[id]
    return ability, exists
}
