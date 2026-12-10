package registry

import "base:runtime"
import "core:log"
import "../model/maps"

Map_Registry :: struct {
    definitions: map[string]maps.Map_Definition
}

create_map_registry :: proc(allocator: runtime.Allocator) -> Map_Registry {
    return Map_Registry{
        definitions= make(map[string]maps.Map_Definition, allocator),
    }
}

register_map :: proc(
    registry: ^Map_Registry,
    map_def: ^maps.Map_Definition,
) -> bool {
    id := map_def.id

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Map '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = map_def^

    log.infof("Registered map '%s'", id)
    return true
}

get_map :: proc(
    registry: ^Map_Registry,
    id: string,
) -> (maps.Map_Definition, bool) {
    map_def, exists := registry.definitions[id]
    return map_def, exists
}
