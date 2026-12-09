package registry

import "base:runtime"
import "core:log"
import "../model/tiles"

Tile_Registry :: struct {
    definitions: map[string]tiles.Tile_Definition,
}

create_tile_registry :: proc(allocator: runtime.Allocator) -> Tile_Registry {
    return Tile_Registry{
        definitions = make(map[string]tiles.Tile_Definition, allocator),
    }
}

register_tile :: proc(
    registry: ^Tile_Registry,
    tile: ^tiles.Tile_Definition,
) -> bool {
    id := tile.id

    if _, exists := registry.definitions[id]; exists {
        log.warnf("Effect '%s' is already registered", id)
        return false
    }

    registry.definitions[id] = tile^

    log.infof("Registered effect '%s'", id)
    return true
}

get_tile :: proc(
    registry: ^Tile_Registry,
    id: string,
) -> (tiles.Tile_Definition, bool) {
    effect, exists := registry.definitions[id]
    return effect, exists
}
