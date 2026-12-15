package main

import "core:log"
import "core:fmt"
import mem "core:mem"
import vmem "core:mem/virtual"
import rl "vendor:raylib"

import "logging"
import "data_loading"
import "game/model/effects"
import "game/parsers"
import "game/registry"

main :: proc() {
    when ODIN_DEBUG {
        track: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track, context.allocator)
        context.allocator = mem.tracking_allocator(&track)

        defer {
            if len(track.allocation_map) > 0 {
                fmt.eprintf("=== %v allocations not freed ===\n",
                    len(track.allocation_map))

                for _, entry in track.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n",
                        entry.size,
                        entry.location,
                    )
                }
            }

            mem.tracking_allocator_destroy(&track)
        }
    }

    logger := logging.setup_logger()
    context.logger = logger
    defer logging.destroy_logger(logger)

    ASSET_MODE_MACOS_APP :: #config(ASSET_MODE_MACOS_APP, false)
    mode := data_loading.ASSET_MODE.DEV
    when ASSET_MODE_MACOS_APP {
        mode = data_loading.ASSET_MODE.MACOS_APP
    }

    document_arena: vmem.Arena
    vmem_err := vmem.arena_init_growing(&document_arena)
    assert(vmem_err == nil, "error initilaizing document arena")
    document_allocator := vmem.arena_allocator(&document_arena)
    defer vmem.arena_destroy(&document_arena)

    definition_arena: vmem.Arena
    vmem_err = vmem.arena_init_growing(&definition_arena)
    assert(vmem_err == nil, "error initializing definition arena")
    definition_allocator := vmem.arena_allocator(&definition_arena)
    defer vmem.arena_destroy(&definition_arena)

    path_resolver, resolver_err := data_loading.create_path_resolver(mode)
    if resolver_err.type != .NONE {
        log.warn(resolver_err.message)
    }
    defer data_loading.delete_path_resolver(&path_resolver)

    loader := data_loading.create_yaml_data_loader(path_resolver)

    document, err := data_loading.load(
        &loader,
        "data/effects/instant_heal.yaml",
        document_allocator,
    )
    if err.type != .NONE {
        log.error(err.message)
        return
    }
    effect, parse_err := parsers.parse_effect(&document, definition_allocator)
    if parse_err.type != .NONE {
        log.error(parse_err.message)
        return
    }

    document2, err2 := data_loading.load(
        &loader,
        "data/effects/heal_over_time.yaml",
        document_allocator,
    )
    if err2.type != .NONE {
        log.error(err2.message)
        return
    }
    effect2, parse_err2 := parsers.parse_effect(&document2, definition_allocator)
    if parse_err2.type != .NONE {
        log.error(parse_err2.message)
        return
    }

    document3, err3 := data_loading.load(
        &loader,
        "data/effects/instant_slow.yaml",
        document_allocator,
    )
    if err3.type != .NONE {
        log.error(err3.message)
        return
    }
    effect3, parse_err3 := parsers.parse_effect(&document3, definition_allocator)
    if parse_err3.type != .NONE {
        log.error(parse_err3.message)
        return
    }

    vmem.arena_free_all(&document_arena)
    effect_regsitry := registry.create_effect_registry(definition_allocator)

    registry.register_effect(&effect_regsitry, &effect)
    registry.register_effect(&effect_regsitry, &effect2)
    registry.register_effect(&effect_regsitry, &effect3)

    //fmt.println(registry.get_effect(&effect_regsitry, "instant_heal"))
    //fmt.println(registry.get_effect(&effect_regsitry, "heal_over_time"))
    //fmt.println(registry.get_effect(&effect_regsitry, "instant_slow"))

    potion_document, p_doc_err := data_loading.load(&loader, "data/items/potions/healing_potion.yaml", document_allocator)

    potion, potion_err := parsers.parse_potion(&potion_document, &effect_regsitry, definition_allocator)
    vmem.arena_free_all(&document_arena)

    potion_registry := registry.create_potion_registry(definition_allocator)

    registry.register_potion(&potion_registry, &potion)

    //fmt.println(registry.get_potion(&potion_registry, "healing_potion"))
    //fmt.println(registry.get_effect(&effect_regsitry, "instant_heal"))

    tile_registry := registry.create_tile_registry(definition_allocator)
    tile_paths: [4]string = {
        "data/tiles/grass_block_basic.yaml",
        "data/tiles/dirt_block_basic.yaml",
        "data/tiles/stone_block_basic.yaml",
        "data/tiles/lootbox.yaml"
    }
    for tile_path in tile_paths {
        tile_document, tile_doc_err := data_loading.load(&loader, tile_path, document_allocator)
        if tile_doc_err.type != .NONE {
            log.error(tile_doc_err.message)
            return
        }

        tile, tile_err := parsers.parse_tile(&tile_document, definition_allocator)
        vmem.arena_free_all(&document_arena)
        if tile_err.type != .NONE {
            log.error(tile_err.message)
            return
        }

        registry.register_tile(&tile_registry, &tile)
    }

    fmt.println(registry.get_tile(&tile_registry, "lootbox"))

    map_document, map_doc_e := data_loading.load(&loader, "maps/grasslands.yaml", document_allocator)
    if map_doc_e.type != .NONE {
        log.error(map_doc_e.message)
        return
    }

    map_def, map_err := parsers.parse_map(&map_document, &tile_registry, definition_allocator)
    vmem.arena_free_all(&document_arena)
    if map_err.type != .NONE {
        log.error(map_err.message)
        return
    }

    map_registry := registry.create_map_registry(definition_allocator)
    registry.register_map(&map_registry, &map_def)
    
    fmt.println(registry.get_map(&map_registry, map_def.id))

    ability_document, a_doc_err := data_loading.load(&loader, "data/abilities/regeneration.yaml", document_allocator)
    if a_doc_err.type != .NONE {
        log.error(a_doc_err.message)
        return
    }
    ability, ability_err := parsers.parse_ability(&ability_document, &effect_regsitry, definition_allocator)
    if ability_err.type != .NONE {
        log.error(ability_err.message)
        return
    }
    vmem.arena_free_all(&document_arena)

    ability_registry := registry.create_ability_registry(definition_allocator)
    registry.register_ability(&ability_registry, &ability)

    fmt.println(registry.get_ability(&ability_registry, "regeneration"))

    armor_document, armor_p_err := data_loading.load(&loader, "data/items/armor/iron_boots.yaml", document_allocator)
    armor, armor_err := parsers.parse_armor(&armor_document, definition_allocator)

    armor_registry := registry.create_armor_registry(definition_allocator)
    registry.register_armor(&armor_registry, &armor)

    fmt.println(registry.get_armor(&armor_registry, "iron_boots"))

    role_registry := registry.create_role_registry(definition_allocator)
    role_paths := [6]string{
        "data/role/assassin.yaml",
        "data/role/bomber.yaml",
        "data/role/bruiser.yaml",
        "data/role/hunter.yaml",
        "data/role/mage.yaml",
        "data/role/tank.yaml",
    }
    for role_path in role_paths {
        role_document, role_doc_err := data_loading.load(&loader, role_path, document_allocator)
        if role_doc_err.type != .NONE {
            log.error(role_doc_err.message)
            return
        }

        role, role_err := parsers.parse_role(&role_document, definition_allocator)
        vmem.arena_free_all(&document_arena)
        if role_err.type != .NONE {
            log.error(role_err.message)
            return
        }

        registry.register_role(&role_registry, &role)
    }

    character_doc, char_doc_err := data_loading.load(
        &loader,
        "data/characters/frank.yaml",
        document_allocator,
    )
    if char_doc_err.type != .NONE {
        log.error(char_doc_err.message)
        return
    }
    character, char_err := parsers.parse_character(
        &character_doc,
        &role_registry,
        &ability_registry,
        definition_allocator,
    )
    vmem.arena_free_all(&document_arena)
    if char_err.type != .NONE {
        log.error(char_err.message)
        return
    }

    character_registry := registry.create_character_registry(definition_allocator)
    registry.register_character(&character_registry, &character)

    fmt.println(registry.get_character(&character_registry, "frank"))

    vmem.arena_free_all(&definition_arena)
}
