package registry

import "base:runtime"
import "core:log"
import "../model/potions"

Potion_Registry :: struct {
    definitions: map[string]potions.Potion
}

create_potion_registry :: proc(allocator: runtime.Allocator) -> Potion_Registry {
    return Potion_Registry{
        definitions= make(map[string]potions.Potion, allocator),
    }
}

register_potion :: proc(
    registry: ^Potion_Registry,
    potion: ^potions.Potion,
) -> bool {
    id := potions.get_potion_id(potion)

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Potion '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = potion^

    log.infof("Registered potion '%s'", id)
    return true
}

get_potion :: proc(
    registry: ^Potion_Registry,
    id: string,
) -> (potions.Potion, bool) {
    potion, exists := registry.definitions[id]
    return potion, exists
}
