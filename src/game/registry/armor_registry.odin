package registry

import "base:runtime"
import "core:log"
import "../model/armor"

Armor_Registry :: struct {
    definitions: map[string]armor.Armor_Definition,
}

create_armor_registry :: proc(allocator: runtime.Allocator) -> Armor_Registry {
    return Armor_Registry{
        definitions = make(map[string]armor.Armor_Definition, allocator),
    }
}

register_armor :: proc(
    registry: ^Armor_Registry,
    armor: ^armor.Armor_Definition,
) -> bool {
    id := armor.id

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Armor '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = armor^

    log.infof("Registered armor '%s'", id)
    return true
}

get_armor :: proc(
    registry: ^Armor_Registry,
    id: string,
) -> (armor.Armor_Definition, bool) {
    armor, exists := registry.definitions[id]
    return armor, exists
}
