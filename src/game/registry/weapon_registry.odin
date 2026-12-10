package registry

import "base:runtime"
import "core:log"
import "../model/weapons"

Weapon_Registry :: struct {
    definitions: map[string]weapons.Weapon,
}

create_weapon_registry :: proc(allocator: runtime.Allocator) -> Weapon_Registry {
    return Weapon_Registry{
        definitions = make(map[string]weapons.Weapon, allocator),
    }
}

register_weapon :: proc(
    registry: ^Weapon_Registry,
    weapon: ^weapons.Weapon,
) -> bool {
    id := weapons.get_weapon_id(weapon)

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Weapon '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = weapon^

    log.infof("Registered weapon '%s'", id)
    return true
}

get_weapon :: proc(
    registry: ^Weapon_Registry,
    id: string,
) -> (weapons.Weapon, bool) {
    weapon, exists := registry.definitions[id]
    return weapon, exists
}