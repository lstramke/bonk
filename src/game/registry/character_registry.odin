package registry

import "base:runtime"
import "core:log"
import "../model/characters"

Character_Registry :: struct {
    definitions: map[string]characters.Character_Definition,
}

create_character_registry :: proc(allocator: runtime.Allocator) -> Character_Registry {
    return Character_Registry{
        definitions = make(map[string]characters.Character_Definition, allocator),
    }
}

register_character :: proc(
    registry: ^Character_Registry,
    character: ^characters.Character_Definition,
) -> bool {
    id := character.id

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Character '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = character^

    log.infof("Registered character '%s'", id)
    return true
}

get_character :: proc(
    registry: ^Character_Registry,
    id: string,
) -> (characters.Character_Definition, bool) {
    character, exists := registry.definitions[id]
    return character, exists
}
