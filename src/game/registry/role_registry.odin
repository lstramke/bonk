package registry

import "base:runtime"
import "core:log"
import "../model/roles"

Role_Registry :: struct {
    definitions: map[string]roles.Role_Definition,
}

create_role_registry :: proc(allocator: runtime.Allocator) -> Role_Registry {
    return Role_Registry{
        definitions = make(map[string]roles.Role_Definition, allocator),
    }
}

register_role :: proc(
    registry: ^Role_Registry,
    role: ^roles.Role_Definition,
) -> bool {
    id := role.id

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Role '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = role^

    log.infof("Registered role '%s'", id)
    return true
}

get_role :: proc(
    registry: ^Role_Registry,
    id: string,
) -> (roles.Role_Definition, bool) {
    role, exists := registry.definitions[id]
    return role, exists
}
