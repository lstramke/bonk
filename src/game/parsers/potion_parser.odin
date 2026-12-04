package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/effects"
import "../model/potions"
import "../model/utils"
import "../registry"

parse_potion :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (potions.Potion, Parse_Error) {
    if len(document.root) == 0 {
        return {}, Parse_Error{
            type = .EMPTY_DOCUMENT,
            message = "potion document is empty",
        }
    }

    potion_type, potion_type_is_ok := required_string(document, "type")
    if !potion_type_is_ok {
        return {}, invalid_potion("field 'type' is missing or must be a string")
    }

    switch potion_type {
    case "drink":
        return parse_drink_potion(document, effect_registry, allocator)
    case "throw":
        return parse_throw_potion(document, effect_registry, allocator)
    case:
        return {}, invalid_potion(
            strings.concatenate({"unsupported potion type: ", potion_type}, allocator),
        )
    }
}

@(private="file")
invalid_potion :: proc(message: string) -> Parse_Error {
    return Parse_Error{type = .INVALID_FORMAT, message = message}
}

@(private="file")
parse_drink_potion :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (potions.Potion, Parse_Error) {
    commons, commons_err := parse_potion_commons(document, effect_registry, allocator)
    if commons_err.type != .NONE {
        return {}, commons_err
    }

    log.debugf("Parsed potion '%s' (type: drink)", commons.id)
    return potions.Potion_Drink{template = commons}, {}
}

@(private="file")
parse_throw_potion :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (potions.Potion, Parse_Error) {
    commons, commons_err := parse_potion_commons(document, effect_registry, allocator)
    if commons_err.type != .NONE {
        return {}, commons_err
    }

    projectile, projectile_err := parse_potion_projectile(document)
    if projectile_err.type != .NONE {
        return {}, projectile_err
    }

    log.debugf("Parsed potion '%s' (type: throw)", commons.id)
    return potions.Potion_Throw{
        template = commons,
        projectile = projectile,
    }, {}
}

@(private="file")
parse_potion_commons :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> (potions.Potion_Commons, Parse_Error) {
    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_potion("field 'id' is missing or must be a string")
    }

    display_name, display_name_is_ok := required_string(document, "display_name")
    if !display_name_is_ok {
        return {}, invalid_potion("field 'display_name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_potion("field 'description' is missing or must be a string")
    }

    stats_mapping, stats_is_ok := required_mapping(document, "stats")
    if !stats_is_ok {
        return {}, invalid_potion("field 'stats' is missing or must be a mapping")
    }

    use_time, use_time_is_number := required_f64(stats_mapping, "use_time")
    if !use_time_is_number {
        return {}, invalid_potion("stat 'use_time' is missing or must be a floating-point number")
    }

    target_name, target_is_ok := required_string(stats_mapping, "target")
    if !target_is_ok {
        return {}, invalid_potion("stat 'target' is missing or must be a string")
    }

    target: potions.Potion_Target
    switch target_name {
        case "self":
            target = .SELF
        case "area":
            target = .AREA
        case:
            return {}, invalid_potion("unsupported potion target")
    }

    area: ^utils.Hitbox = nil
    if target == .AREA {
        area_mapping, area_mapping_is_ok := required_mapping(stats_mapping, "area")
        if !area_mapping_is_ok {
            return {}, invalid_potion("stat 'area' is required and must be a mapping when target is 'area'")
        }

        parsed_area, area_err := parse_hitbox(area_mapping)
        if area_err.type != .NONE {
            return {}, area_err
        }
        area = new(utils.Hitbox, allocator)
        area^ = parsed_area
    } else if _, has_area := stats_mapping["area"]; has_area {
        log.warnf("Potion '%s' defines 'stats.area' for target '%s'; ignoring area", id, target_name)
    }

    potion_effects, effects_err := parse_potion_effects(
        document,
        effect_registry,
        allocator,
    )
    if effects_err.type != .NONE {
        return {}, effects_err
    }

    assets, assets_err := parse_potion_assets(document, allocator)
    if assets_err.type != .NONE {
        return {}, assets_err
    }

    return potions.Potion_Commons{
        id = strings.clone(id, allocator),
        display_name = strings.clone(display_name, allocator),
        description = strings.clone(description, allocator),
        use_time = use_time,
        target = target,
        area = area,
        effects = potion_effects,
        assets = assets,
    }, {}
}

@(private="file")
parse_potion_effects :: proc(
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> ([]effects.Effect, Parse_Error) {
    effect_values, effects_are_array := required_array(document, "stats", "effects")
    if !effects_are_array || len(effect_values) == 0 {
        return nil, invalid_potion("stat 'effects' is missing or must be a non-empty array")
    }

    parsed_effects := make([]effects.Effect, len(effect_values), allocator)
    for effect_value, index in effect_values {
        effect_mapping, is_mapping := effect_value.(map[string]data_loading.DocumentValue)
        if !is_mapping {
            return nil, invalid_potion("effect entries must be mappings")
        }

        id, id_is_string := required_string(effect_mapping, "id")
        if !id_is_string {
            return nil, invalid_potion("effect entry field 'id' is missing or must be a string")
        }

        effect, effect_exists := registry.get_effect(effect_registry, id)
        if !effect_exists {
            return nil, invalid_potion(strings.concatenate({"effect '", id, "' is not registered"}, allocator))
        }

        _, has_overrides := effect_mapping["overrides"]
        if has_overrides {
            overrides, is_mapping := required_mapping(effect_mapping, "overrides")
            if !is_mapping {
                return nil, invalid_potion("effect 'overrides' must be a mapping")
            }

            apply_effect_overrides(&effect, overrides)
        }

        parsed_effects[index] = effect
    }

    return parsed_effects, {}
}

@(private="file")
apply_effect_overrides :: proc(
    effect: ^effects.Effect,
    overrides: map[string]data_loading.DocumentValue,
) {
    switch &value in effect {
    case effects.Instant_Heal:
        amount, amount_is_ok := required_f64(overrides, "amount")
        if !amount_is_ok {
            log.warnf(
                "Effect '%s' override 'amount' is missing or must be a floating-point number; keeping default",
                value.id,
            )
        } else {
            value.amount = amount
        }

    case effects.Heal_Over_Time:
        amount_per_tick, amount_per_tick_is_ok := required_f64(overrides, "amount_per_tick")
        if !amount_per_tick_is_ok {
            log.warnf(
                "Effect '%s' override 'amount_per_tick' is missing or must be a floating-point number; keeping default",
                value.id,
            )
        } else {
            value.amount_per_tick = amount_per_tick
        }
        duration, duration_is_ok := required_f64(overrides, "duration")
        if !duration_is_ok {
            log.warnf(
                "Effect '%s' override 'duration' is missing or must be a floating-point number; keeping default",
                value.id,
            )
        } else {
            value.duration = duration
        }

    case effects.Speed_Modifier:
        multiplier, multiplier_is_ok := required_f64(overrides, "multiplier")
        if !multiplier_is_ok {
            log.warnf(
                "Effect '%s' override 'multiplier' is missing or must be a floating-point number; keeping default",
                value.id,
            )
        } else {
            value.multiplier = multiplier
        }
        duration, duration_is_ok := required_f64(overrides, "duration")
        if !duration_is_ok {
            log.warnf(
                "Effect '%s' override 'duration' is missing or must be a floating-point number; keeping default",
                value.id,
            )
        } else {
            value.duration = duration
        }
    }
}

@(private="file")
parse_potion_projectile :: proc(
    document: ^data_loading.Document,
) -> (utils.Projectile, Parse_Error) {
    projectile_mapping, projectile_is_ok := required_mapping(document, "stats", "projectile")
    if !projectile_is_ok {
        return {}, invalid_potion("stat 'projectile' is required for throw potions")
    }

    speed, speed_is_number := required_f64(projectile_mapping, "speed")
    if !speed_is_number {
        return {}, invalid_potion("projectile 'speed' is missing or must be a floating-point number")
    }

    lifetime, lifetime_is_number := required_f64(projectile_mapping, "lifetime")
    if !lifetime_is_number {
        return {}, invalid_potion("projectile 'lifetime' is missing or must be a floating-point number")
    }

    hitbox_mapping, hitbox_is_ok := required_mapping(projectile_mapping, "hitbox")
    if !hitbox_is_ok {
        return {}, invalid_potion("projectile 'hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_hitbox(hitbox_mapping)
    if hitbox_err.type != .NONE {
        return {}, hitbox_err
    }

    trajectory_name, trajectory_is_string := required_string(projectile_mapping, "trajectory")
    if !trajectory_is_string {
        return {}, invalid_potion("projectile 'trajectory' is missing or must be a string")
    }

    trajectory, trajectory_is_supported := utils.trajectory_from_string(trajectory_name)
    if !trajectory_is_supported {
        return {}, invalid_potion("unsupported projectile trajectory")
    }

    return utils.Projectile{
        speed = speed,
        lifetime = lifetime,
        trajectory = trajectory,
        hitbox = hitbox,
    }, {}
}

@(private="file")
parse_hitbox :: proc(
    hitbox_mapping: map[string]data_loading.DocumentValue,
) -> (utils.Hitbox, Parse_Error) {
    hitbox_type, type_is_string := required_string(hitbox_mapping, "type")
    if !type_is_string {
        return {}, invalid_potion("hitbox 'type' is missing or must be a string")
    }

    if hitbox_type != "circle" {
        return {}, invalid_potion("unsupported hitbox type for potions")
    }

    radius, radius_is_number := required_f64(hitbox_mapping, "radius")
    if !radius_is_number {
        return {}, invalid_potion(
            "circle hitbox 'radius' is missing or must be a floating-point number",
        )
    }
    if radius <= 0 {
        return {}, invalid_potion("circle hitbox 'radius' must be a positive number")
    }

    return utils.Circle_Hitbox{radius = radius}, {}
}

@(private="file")
parse_potion_assets :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (utils.Assets, Parse_Error) {
    base_mapping :: "assets"

    assets_mapping, assets_is_ok := required_mapping(document, base_mapping)
    if !assets_is_ok {
        return {}, invalid_potion("field 'assets' is missing or must be a mapping")
    }

    spritesheet, spritesheet_is_ok := required_string(assets_mapping, "spritesheet")
    if !spritesheet_is_ok {
        return {}, invalid_potion("asset 'spritesheet' is missing or must be a string")
    }

    animation_mapping, is_mapping := required_mapping(assets_mapping, "animation")
    if !is_mapping || len(animation_mapping) == 0 {
        return {}, invalid_potion("asset 'animation' is missing or must be a non-empty mapping")
    }

    animations := make(map[string]utils.Animation, allocator)
    for name, _ in animation_mapping {
        animation_definition, is_definition := required_mapping(animation_mapping, name)
        if !is_definition {
            return {}, invalid_potion("animation definitions must be mappings")
        }

        frame_array, frame_array_is_ok := required_array(animation_definition, "frames")
        if !frame_array_is_ok {
            return {}, invalid_potion("animation 'frames' is missing or must be an integer array")
        }

        frames := make([]int, len(frame_array), allocator)
        for value, index in frame_array {
            frame, is_integer := value.(i64)
            if !is_integer {
                return {}, invalid_potion("animation 'frames' must contain only integers")
            }
            frames[index] = int(frame)
        }

        fps_integer, fps_is_integer := required_i64(animation_definition, "fps")
        if !fps_is_integer {
            return {}, invalid_potion("animation 'fps' is missing or must be an integer")
        }

        animations[strings.clone(name, allocator)] = utils.Animation{
            frames = frames,
            fps = fps_integer,
        }
    }

    clips := make(map[string]string, allocator)
    audio_value, has_audio := assets_mapping["audio"]
    if has_audio {
        if _, is_null := audio_value.(data_loading.Null); !is_null {
            audio_mapping, is_mapping := required_mapping(assets_mapping, "audio")
            if !is_mapping {
                return {}, invalid_potion("asset 'audio' must be a mapping or null")
            }

            for name, clip_value in audio_mapping {
                if _, is_null := clip_value.(data_loading.Null); is_null {
                    continue
                }

                clip, is_string := required_string(audio_mapping, name)
                if !is_string {
                    return {}, invalid_potion("audio clip paths must be strings or null")
                }

                clips[strings.clone(name, allocator)] = strings.clone(clip, allocator)
            }
        }
    }

    return utils.Assets{
        visual = utils.Spritesheet{
            path = strings.clone(spritesheet, allocator),
            animations = animations,
        },
        audio = utils.Audio{clips = clips},
    }, {}
}
