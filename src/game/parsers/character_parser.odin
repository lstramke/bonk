package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/armor"
import "../model/characters"
import "../model/utils"
import "../registry"

parse_character :: proc(
    document: ^data_loading.Document,
    role_registry: ^registry.Role_Registry,
    ability_registry: ^registry.Ability_Registry,
    allocator: runtime.Allocator,
) -> (characters.Character_Definition, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("character document is empty")
    }
    if role_registry == nil {
        return {}, invalid_format("role registry is required to resolve character role")
    }
    if ability_registry == nil {
        return {}, invalid_format("ability registry is required to resolve character abilities")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok || len(id) == 0 {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    display_name, display_name_is_ok := required_string(document, "display_name")
    if !display_name_is_ok || len(display_name) == 0 {
        return {}, invalid_format("field 'display_name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_format("field 'description' is missing or must be a string")
    }

    role_id, role_id_is_ok := required_string(document, "role_id")
    if !role_id_is_ok || len(role_id) == 0 {
        return {}, invalid_format("field 'role_id' is missing or must be a string")
    }
    if _, role_exists := registry.get_role(role_registry, role_id); !role_exists {
        return {}, invalid_format(strings.concatenate({"role '", role_id, "' is not registered"}, allocator))
    }

    stats_mapping, stats_is_ok := required_mapping(document, "stats")
    if !stats_is_ok {
        return {}, invalid_format("field 'stats' is missing or must be a mapping")
    }
    stats, stats_err := parse_character_stats(stats_mapping)
    if stats_err.type != .NONE {
        return {}, stats_err
    }

    abilities_mapping, abilities_is_ok := required_mapping(document, "abilities")
    if !abilities_is_ok {
        return {}, invalid_format("field 'abilities' is missing or must be a mapping")
    }
    character_abilities, abilities_err := parse_character_abilities(
        abilities_mapping,
        ability_registry,
        allocator,
    )
    if abilities_err.type != .NONE {
        return {}, abilities_err
    }

    equipment: characters.Character_Equipment
    if _, has_equipment := document.root["equipment"]; has_equipment {
        equipment_mapping, equipment_is_ok := required_mapping(document, "equipment")
        if !equipment_is_ok {
            return {}, invalid_format("field 'equipment' must be a mapping")
        }
        parsed_equipment, equipment_err := parse_character_equipment(
            equipment_mapping,
            allocator,
        )
        if equipment_err.type != .NONE {
            return {}, equipment_err
        }
        equipment = parsed_equipment
    }

    collision_mapping, collision_is_ok := required_mapping(document, "collision")
    if !collision_is_ok {
        return {}, invalid_format("field 'collision' is missing or must be a mapping")
    }
    collision, collision_err := parse_character_collision(collision_mapping)
    if collision_err.type != .NONE {
        return {}, collision_err
    }

    assets_mapping, assets_is_ok := required_mapping(document, "assets")
    if !assets_is_ok {
        return {}, invalid_format("field 'assets' is missing or must be a mapping")
    }
    assets, assets_err := parse_character_assets(assets_mapping, allocator)
    if assets_err.type != .NONE {
        return {}, assets_err
    }

    log.debugf("Parsed character '%s' (role: %s)", id, role_id)
    return characters.Character_Definition{
        id = strings.clone(id, allocator),
        display_name = strings.clone(display_name, allocator),
        description = strings.clone(description, allocator),
        role_id = strings.clone(role_id, allocator),
        stats = stats,
        abilities = character_abilities,
        equipment = equipment,
        collision = collision,
        assets = assets,
    }, {}
}

@(private="file")
parse_character_stats :: proc(
    stats_mapping: map[string]data_loading.DocumentValue,
) -> (characters.Character_Stats, Parse_Error) {
    movement_speed, speed_ok := required_f64(stats_mapping, "movement_speed")
    if !speed_ok || movement_speed <= 0 {
        return {}, invalid_format("'stats.movement_speed' is missing or must be a positive floating-point number")
    }

    health, health_ok := required_f64(stats_mapping, "health")
    if !health_ok || health <= 0 {
        return {}, invalid_format("'stats.health' is missing or must be a positive floating-point number")
    }

    health_regen, regen_ok := required_f64(stats_mapping, "health_regeneration")
    if !regen_ok || health_regen < 0 {
        return {}, invalid_format("'stats.health_regeneration' is missing or must be a non-negative floating-point number")
    }

    armor_mapping, armor_ok := required_mapping(stats_mapping, "armor")
    if !armor_ok {
        return {}, invalid_format("'stats.armor' is missing or must be a mapping")
    }
    physical_armor, phys_ok := required_f64(armor_mapping, "physical")
    if !phys_ok || physical_armor < 0 {
        return {}, invalid_format("'stats.armor.physical' is missing or must be a non-negative floating-point number")
    }
    magic_armor, magic_ok := required_f64(armor_mapping, "magic")
    if !magic_ok || magic_armor < 0 {
        return {}, invalid_format("'stats.armor.magic' is missing or must be a non-negative floating-point number")
    }

    modifiers_mapping, modifiers_ok := required_mapping(stats_mapping, "damage_modifiers")
    if !modifiers_ok {
        return {}, invalid_format("'stats.damage_modifiers' is missing or must be a mapping")
    }

    melee_mapping, melee_ok := required_mapping(modifiers_mapping, "melee")
    if !melee_ok {
        return {}, invalid_format("'stats.damage_modifiers.melee' is missing or must be a mapping")
    }
    melee, melee_err := parse_damage_type_modifiers(melee_mapping)
    if melee_err.type != .NONE {
        return {}, melee_err
    }

    range_mapping, range_ok := required_mapping(modifiers_mapping, "range")
    if !range_ok {
        return {}, invalid_format("'stats.damage_modifiers.range' is missing or must be a mapping")
    }
    range, range_err := parse_damage_type_modifiers(range_mapping)
    if range_err.type != .NONE {
        return {}, range_err
    }

    explosive_mapping, explosive_ok := required_mapping(modifiers_mapping, "explosive")
    if !explosive_ok {
        return {}, invalid_format("'stats.damage_modifiers.explosive' is missing or must be a mapping")
    }
    explosive, explosive_err := parse_damage_type_modifiers(explosive_mapping)
    if explosive_err.type != .NONE {
        return {}, explosive_err
    }

    return characters.Character_Stats{
        movement_speed = movement_speed,
        health = health,
        health_regeneration = health_regen,
        armor = armor.Armor_Stats{
            physical = physical_armor,
            magic = magic_armor,
        },
        damage_modifiers = utils.Damage_Modifiers{
            melee = melee,
            range = range,
            explosive = explosive,
        },
    }, {}
}

@(private="file")
parse_damage_type_modifiers :: proc(
    mapping: map[string]data_loading.DocumentValue,
) -> (utils.Damage_Type_Modifiers, Parse_Error) {
    physical, phys_ok := required_f64(mapping, "physical")
    if !phys_ok || physical < 0 {
        return {}, invalid_format("damage modifier 'physical' is missing or must be a non-negative floating-point number")
    }

    magic, magic_ok := required_f64(mapping, "magic")
    if !magic_ok || magic < 0 {
        return {}, invalid_format("damage modifier 'magic' is missing or must be a non-negative floating-point number")
    }

    return utils.Damage_Type_Modifiers{
        physical = physical,
        magic = magic,
    }, {}
}

@(private="file")
parse_character_abilities :: proc(
    abilities_mapping: map[string]data_loading.DocumentValue,
    ability_registry: ^registry.Ability_Registry,
    allocator: runtime.Allocator,
) -> (characters.Character_Abilities, Parse_Error) {
    active_mapping, active_is_ok := required_mapping(abilities_mapping, "active")
    if !active_is_ok {
        return {}, invalid_format("'abilities.active' is missing or must be a mapping")
    }

    active_id, active_id_ok := required_string(active_mapping, "id")
    if !active_id_ok || len(active_id) == 0 {
        return {}, invalid_format("'abilities.active.id' is missing or must be a string")
    }
    if _, exists := registry.get_ability(ability_registry, active_id); !exists {
        return {}, invalid_format(strings.concatenate({"ability '", active_id, "' is not registered"}, allocator))
    }

    passive_ids: []string
    if passive_value, has_passive := abilities_mapping["passive"]; has_passive {
        parsed_passives, passive_err := parse_optional_string_list(
            passive_value,
            "'abilities.passive'",
            allocator,
        )
        if passive_err.type != .NONE {
            return {}, passive_err
        }
        passive_ids = parsed_passives
    }

    return characters.Character_Abilities{
        active_id = strings.clone(active_id, allocator),
        passive_ids = passive_ids,
    }, {}
}

@(private="file")
parse_character_equipment :: proc(
    equipment_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (characters.Character_Equipment, Parse_Error) {
    if items_value, has_items := equipment_mapping["starting_items"]; has_items {
        items, items_err := parse_optional_string_list(
            items_value,
            "'equipment.starting_items'",
            allocator,
        )
        if items_err.type != .NONE {
            return {}, items_err
        }
        return characters.Character_Equipment{starting_items = items}, {}
    }

    return {}, {}
}

@(private="file")
parse_character_collision :: proc(
    collision_mapping: map[string]data_loading.DocumentValue,
) -> (characters.Character_Collision, Parse_Error) {
    width, width_ok := required_i64(collision_mapping, "width")
    if !width_ok || width <= 0 {
        return {}, invalid_format("'collision.width' is missing or must be a positive integer")
    }

    height, height_ok := required_i64(collision_mapping, "height")
    if !height_ok || height <= 0 {
        return {}, invalid_format("'collision.height' is missing or must be a positive integer")
    }

    crouch_height, crouch_ok := required_i64(collision_mapping, "crouch_height")
    if !crouch_ok || crouch_height <= 0 || crouch_height > height {
        return {}, invalid_format("'collision.crouch_height' must be a positive integer not exceeding 'height'")
    }

    pivot_values, pivot_is_array := required_array(collision_mapping, "pivot")
    if !pivot_is_array {
        return {}, invalid_format("'collision.pivot' is missing or must contain two integers")
    }
    pivot, pivot_valid := parse_i64_pair(pivot_values)
    if !pivot_valid {
        return {}, invalid_format("'collision.pivot' must contain two integers")
    }

    return characters.Character_Collision{
        width = width,
        height = height,
        crouch_height = crouch_height,
        pivot = pivot,
    }, {}
}

@(private="file")
parse_character_assets :: proc(
    assets_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (characters.Character_Assets, Parse_Error) {
    sprite_sheet, sheet_ok := required_string(assets_mapping, "sprite_sheet")
    if !sheet_ok || len(sprite_sheet) == 0 {
        return {}, invalid_format("'assets.sprite_sheet' is missing or must be a string")
    }

    frame_size_values, frame_size_is_array := required_array(assets_mapping, "frame_size")
    if !frame_size_is_array {
        return {}, invalid_format("'assets.frame_size' is missing or must contain two positive integers")
    }
    frame_size, frame_size_valid := parse_i64_pair(frame_size_values)
    if !frame_size_valid || frame_size.x <= 0 || frame_size.y <= 0 {
        return {}, invalid_format("'assets.frame_size' must contain two positive integers")
    }

    scale, scale_ok := required_f64(assets_mapping, "scale")
    if !scale_ok || scale <= 0 {
        return {}, invalid_format("'assets.scale' is missing or must be a positive floating-point number")
    }

    pivot_values, pivot_is_array := required_array(assets_mapping, "pivot")
    if !pivot_is_array {
        return {}, invalid_format("'assets.pivot' is missing or must contain two integers")
    }
    pivot, pivot_valid := parse_i64_pair(pivot_values)
    if !pivot_valid {
        return {}, invalid_format("'assets.pivot' must contain two integers")
    }

    icon, icon_err := parse_optional_asset_path(assets_mapping, "icon", "'assets.icon'", allocator)
    if icon_err.type != .NONE {
        return {}, icon_err
    }

    portrait, portrait_err := parse_optional_asset_path(
        assets_mapping,
        "portrait",
        "'assets.portrait'",
        allocator,
    )
    if portrait_err.type != .NONE {
        return {}, portrait_err
    }

    animations_mapping, animations_ok := required_mapping(assets_mapping, "animations")
    if !animations_ok || len(animations_mapping) == 0 {
        return {}, invalid_format("'assets.animations' is missing or must be a non-empty mapping")
    }

    animations, anim_err := parse_character_animations(animations_mapping, allocator)
    if anim_err.type != .NONE {
        return {}, anim_err
    }

    clips := make(map[string]string, allocator)
    if audio_value, has_audio := assets_mapping["audio"]; has_audio {
        if _, is_null := audio_value.(data_loading.Null); !is_null {
            audio_mapping, audio_is_mapping := required_mapping(assets_mapping, "audio")
            if !audio_is_mapping {
                return {}, invalid_format("'assets.audio' must be a mapping or null")
            }

            for clip_name, clip_value in audio_mapping {
                if _, clip_is_null := clip_value.(data_loading.Null); clip_is_null {
                    continue
                }
                clip_path, clip_is_string := required_string(audio_mapping, clip_name)
                if !clip_is_string || len(clip_path) == 0 {
                    return {}, invalid_format("'assets.audio' clip paths must be strings or null")
                }
                clips[strings.clone(clip_name, allocator)] = strings.clone(clip_path, allocator)
            }
        }
    }

    return characters.Character_Assets{
        frame_size = frame_size,
        scale = scale,
        pivot = pivot,
        icon = icon,
        portrait = portrait,
        assets = utils.Assets{
            visual = utils.Spritesheet{
                path = strings.clone(sprite_sheet, allocator),
                animations = animations,
            },
            audio = utils.Audio{clips = clips},
        },
    }, {}
}

@(private="file")
parse_character_animations :: proc(
    animations_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (map[string]utils.Animation, Parse_Error) {
    animations := make(map[string]utils.Animation, allocator)

    for anim_key, anim_value in animations_mapping {
        #partial switch v in anim_value {
        case string:
            if len(v) == 0 {
                return nil, invalid_format("'assets.animations' entries must be animation definitions or non-empty strings")
            }
            animations[strings.clone(anim_key, allocator)] = utils.Animation{}

        case map[string]data_loading.DocumentValue:
            frame_values, frames_ok := required_array(v, "frames")
            if !frames_ok || len(frame_values) == 0 {
                return nil, invalid_format(strings.concatenate(
                    {"animation '", anim_key, "' frames must be a non-empty sequence"},
                    allocator,
                ))
            }

            frames := make([]int, len(frame_values), allocator)
            for frame_value, i in frame_values {
                frame, is_int := frame_value.(i64)
                if !is_int {
                    return nil, invalid_format(strings.concatenate(
                        {"animation '", anim_key, "' frame indices must be integers"},
                        allocator,
                    ))
                }
                frames[i] = int(frame)
            }

            fps, fps_ok := required_i64(v, "fps")
            if !fps_ok {
                return nil, invalid_format(strings.concatenate(
                    {"animation '", anim_key, "' fps must be an integer"},
                    allocator,
                ))
            }

            animations[strings.clone(anim_key, allocator)] = utils.Animation{
                frames = frames,
                fps = fps,
            }

        case:
            return nil, invalid_format("'assets.animations' entries must be animation definitions or non-empty strings")
        }
    }

    return animations, {}
}

@(private="file")
parse_optional_asset_path :: proc(
    mapping: map[string]data_loading.DocumentValue,
    key: string,
    field_label: string,
    allocator: runtime.Allocator,
) -> (Maybe(string), Parse_Error) {
    value, exists := mapping[key]
    if !exists {
        return nil, {}
    }

    #partial switch v in value {
    case data_loading.Null:
        return nil, {}
    case string:
        if len(v) == 0 {
            return nil, invalid_format(strings.concatenate({field_label, " must be a path or null"}, allocator))
        }
        return strings.clone(v, allocator), {}
    case:
        return nil, invalid_format(strings.concatenate({field_label, " must be a path or null"}, allocator))
    }
}

@(private="file")
parse_optional_string_list :: proc(
    value: data_loading.DocumentValue,
    field_label: string,
    allocator: runtime.Allocator,
) -> ([]string, Parse_Error) {
    if _, is_null := value.(data_loading.Null); is_null {
        return nil, {}
    }

    entries, is_array := value.([]data_loading.DocumentValue)
    if !is_array {
        return nil, invalid_format(strings.concatenate({field_label, " must be a sequence of strings"}, allocator))
    }
    if len(entries) == 0 {
        return nil, {}
    }

    result := make([]string, len(entries), allocator)
    for entry, i in entries {
        str, is_string := entry.(string)
        if !is_string || len(str) == 0 {
            return nil, invalid_format(strings.concatenate({field_label, " entries must be non-empty strings"}, allocator))
        }
        result[i] = strings.clone(str, allocator)
    }

    return result, {}
}
