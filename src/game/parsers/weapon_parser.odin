package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/utils"
import "../model/weapons"

parse_weapon :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (weapons.Weapon, Parse_Error) {
    if len(document.root) == 0 {
        return {}, empty_document("weapon document is empty")
    }

    id, id_is_ok := required_string(document, "id")
    if !id_is_ok {
        return {}, invalid_format("field 'id' is missing or must be a string")
    }

    weapon_type, type_is_ok := required_string(document, "type")
    if !type_is_ok {
        return {}, invalid_format("field 'type' is missing or must be a string")
    }

    display_name, display_name_is_ok := required_string(document, "display_name")
    if !display_name_is_ok {
        return {}, invalid_format("field 'display_name' is missing or must be a string")
    }

    description, description_is_ok := required_string(document, "description")
    if !description_is_ok {
        return {}, invalid_format("field 'description' is missing or must be a string")
    }

    weapon_range, range_is_ok := required_f64(document, "stats", "range")
    if !range_is_ok {
        return {}, invalid_format("'stats.range' is missing or must be a number")
    }

    damage, damage_err := parse_weapon_damage(document, allocator)
    if damage_err.type != .NONE {
        return {}, damage_err
    }

    attack, attack_err := parse_weapon_attack(document, allocator)
    if attack_err.type != .NONE {
        return {}, attack_err
    }

    assets, assets_err := parse_weapon_assets(document, allocator)
    if assets_err.type != .NONE {
        return {}, assets_err
    }

    commons := weapons.Weapon_Common{
        id = strings.clone(id, allocator),
        display_name = strings.clone(display_name, allocator),
        description = strings.clone(description, allocator),
        damage = damage,
        attack = attack,
        assets = assets,
    }

    weapon: weapons.Weapon
    parse_err: Parse_Error

    switch weapon_type {
    case "melee":
        weapon, parse_err = parse_melee_weapon(document, commons, f32(weapon_range), allocator)
    case "range":
        weapon, parse_err = parse_ranged_weapon(document, commons, f32(weapon_range), allocator)
    case "explosive":
        weapon, parse_err = parse_explosive_weapon(document, commons, f32(weapon_range), allocator)
    case:
        return {}, invalid_format(strings.concatenate(
            {"unsupported weapon type: ", weapon_type},
            allocator,
        ))
    }

    if parse_err.type != .NONE {
        return {}, parse_err
    }

    log.debugf("Parsed weapon '%s' (type: %s)", id, weapon_type)
    return weapon, {}
}

@(private="file")
parse_weapon_damage :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (map[utils.Damage_Type]f64, Parse_Error) {
    damage_types, damage_types_ok := required_array(document, "damage_type")
    if !damage_types_ok {
        return {}, invalid_format("field 'damage_type' is missing or must be a sequence")
    }
    if len(damage_types) == 0 {
        return {}, invalid_format("'damage_type' must contain at least one damage type")
    }

    declared_types := make(map[utils.Damage_Type]bool, allocator)
    for damage_type_value in damage_types {
        damage_type_name, is_string := damage_type_value.(string)
        if !is_string {
            return {}, invalid_format("'damage_type' entries must be strings")
        }

        damage_type: utils.Damage_Type
        switch damage_type_name {
        case "physical":
            damage_type = .PHYSICAL
        case "magic":
            damage_type = .MAGIC
        case:
            return {}, invalid_format(strings.concatenate(
                {"unsupported damage type: ", damage_type_name},
                allocator,
            ))
        }

        if _, already_declared := declared_types[damage_type]; already_declared {
            return {}, invalid_format(strings.concatenate(
                {"duplicate damage type: ", damage_type_name},
                allocator,
            ))
        }
        declared_types[damage_type] = true
    }

    damage_mapping, damage_ok := required_mapping(document, "stats", "damage")
    if !damage_ok {
        return {}, invalid_format("field 'stats.damage' is missing or must be a mapping")
    }

    damage := make(map[utils.Damage_Type]f64, allocator)
    for damage_type_name, _ in damage_mapping {
        damage_type: utils.Damage_Type
        switch damage_type_name {
        case "physical":
            damage_type = .PHYSICAL
        case "magic":
            damage_type = .MAGIC
        case:
            return {}, invalid_format(strings.concatenate(
                {"unsupported damage type in 'stats.damage': ", damage_type_name},
                allocator,
            ))
        }

        if _, declared := declared_types[damage_type]; !declared {
            return {}, invalid_format(strings.concatenate(
                {"'stats.damage' contains undeclared damage type: ", damage_type_name},
                allocator,
            ))
        }

        damage_amount, amount_is_ok := required_f64(damage_mapping, damage_type_name)
        if !amount_is_ok {
            return {}, invalid_format(strings.concatenate(
                {"damage value for '", damage_type_name, "' must be a number"},
                allocator,
            ))
        }
        damage[damage_type] = damage_amount
    }

    if len(damage) != len(declared_types) {
        return {}, invalid_format("'stats.damage' must define every declared damage type")
    }
    return damage, {}
}

@(private="file")
parse_weapon_attack :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (weapons.Attack, Parse_Error) {
    mode_name, mode_is_ok := required_string(document, "stats", "attack", "mode")
    if !mode_is_ok {
        return {}, invalid_format("'stats.attack.mode' is missing or must be a string")
    }

    mode: weapons.Attack_Mode
    switch mode_name {
    case "single":
        mode = .SINGLE
    case "swing":
        mode = .SWING
    case:
        return {}, invalid_format(strings.concatenate(
            {"unsupported attack mode: ", mode_name},
            allocator,
        ))
    }

    cooldown, cooldown_is_ok := required_f64(document, "stats", "attack", "cooldown")
    if !cooldown_is_ok {
        return {}, invalid_format("'stats.attack.cooldown' is missing or must be a number")
    }

    use_time, use_time_is_ok := required_f64(document, "stats", "attack", "use_time")
    if !use_time_is_ok {
        return {}, invalid_format("'stats.attack.use_time' is missing or must be a number")
    }

    return weapons.Attack{
        mode = mode,
        cooldown = f32(cooldown),
        use_time = f32(use_time),
    }, {}
}

@(private="file")
parse_weapon_assets :: proc(
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (utils.Assets, Parse_Error) {
    spritesheet_path, path_is_ok := required_string(document, "assets", "spritesheet")
    if !path_is_ok {
        return {}, invalid_format("'assets.spritesheet' is missing or must be a string")
    }

    animations_mapping, animations_ok := required_mapping(document, "assets", "animations")
    if !animations_ok {
        return {}, invalid_format("'assets.animations' is missing or must be a mapping")
    }

    animations := make(map[string]utils.Animation, allocator)
    for name, animation_value in animations_mapping {
        animation_mapping, is_mapping := animation_value.(map[string]data_loading.DocumentValue)
        if !is_mapping {
            return {}, invalid_format(strings.concatenate(
                {"animation '", name, "' must be a mapping"},
                allocator,
            ))
        }

        frame_values, frames_ok := required_array(animation_mapping, "frames")
        if !frames_ok || len(frame_values) == 0 {
            return {}, invalid_format(strings.concatenate(
                {"animation '", name, "' frames must be a non-empty sequence"},
                allocator,
            ))
        }

        frames := make([]int, len(frame_values), allocator)
        for frame_value, i in frame_values {
            frame, is_integer := frame_value.(i64)
            if !is_integer {
                return {}, invalid_format(strings.concatenate(
                    {"animation '", name, "' frame indices must be integers"},
                    allocator,
                ))
            }
            frames[i] = int(frame)
        }

        fps: f32
        _, has_fps := animation_mapping["fps"]
        if has_fps {
            fps_number, fps_is_integer := required_i64(animation_mapping, "fps")
            if !fps_is_integer {
                return {}, invalid_format(strings.concatenate(
                    {"animation '", name, "' fps must be an integer"},
                    allocator,
                ))
            }
            fps = f32(fps_number)
        }

        animations[strings.clone(name, allocator)] = utils.Animation{
            frames = frames,
            fps = fps,
        }
    }

    audio_mapping, audio_ok := required_mapping(document, "assets", "audio")
    if !audio_ok {
        return {}, invalid_format("'assets.audio' is missing or must be a mapping")
    }

    clips := make(map[string]string, allocator)
    for name, clip_value in audio_mapping {
        clip_path, is_string := clip_value.(string)
        if !is_string {
            return {}, invalid_format("'assets.audio' clip paths must be strings")
        }
        clips[strings.clone(name, allocator)] = strings.clone(clip_path, allocator)
    }

    return utils.Assets{
        visual = utils.Spritesheet{
            path = strings.clone(spritesheet_path, allocator),
            animations = animations,
        },
        audio = utils.Audio{clips = clips},
    }, {}
}

@(private="file")
parse_melee_weapon :: proc(
    document: ^data_loading.Document,
    commons: weapons.Weapon_Common,
    range: f32,
    allocator: runtime.Allocator,
) -> (weapons.Weapon, Parse_Error) {
    hitbox_mapping, hitbox_ok := required_mapping(document, "stats", "hitbox")
    if !hitbox_ok {
        return {}, invalid_format("'stats.hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_mapping, allocator)
    if hitbox_err.type != .NONE {
        return {}, hitbox_err
    }

    return weapons.Melee_Weapon{
        common = commons,
        range = range,
        hitbox = hitbox,
    }, {}
}

@(private="file")
parse_ranged_weapon :: proc(
    document: ^data_loading.Document,
    commons: weapons.Weapon_Common,
    range: f32,
    allocator: runtime.Allocator,
) -> (weapons.Weapon, Parse_Error) {
    projectile_mapping, projectile_ok := required_mapping(document, "stats", "projectile")
    if !projectile_ok {
        return {}, invalid_format("'stats.projectile' is missing or must be a mapping")
    }
    projectile, projectile_err := parse_weapon_projectile(projectile_mapping, allocator)
    if projectile_err.type != .NONE {
        return {}, projectile_err
    }

    return weapons.Ranged_Weapon{
        common = commons,
        range = range,
        projectile = projectile,
    }, {}
}

@(private="file")
parse_explosive_weapon :: proc(
    document: ^data_loading.Document,
    commons: weapons.Weapon_Common,
    range: f32,
    allocator: runtime.Allocator,
) -> (weapons.Weapon, Parse_Error) {
    delivery_mapping, delivery_ok := required_mapping(document, "stats", "delivery")
    if !delivery_ok {
        return {}, invalid_format("'stats.delivery' is missing or must be a mapping")
    }
    delivery, delivery_err := parse_weapon_projectile(delivery_mapping, allocator)
    if delivery_err.type != .NONE {
        return {}, delivery_err
    }

    explosion_mapping, explosion_ok := required_mapping(document, "stats", "explosion")
    if !explosion_ok {
        return {}, invalid_format("'stats.explosion' is missing or must be a mapping")
    }

    explosion, explosion_err := parse_weapon_explosion(explosion_mapping, allocator)
    if explosion_err.type != .NONE {
        return {}, explosion_err
    }

    return weapons.Explosive_Weapon{
        common = commons,
        range = range,
        delivery = delivery,
        explosion = explosion,
    }, {}
}

@(private="file")
parse_weapon_projectile :: proc(
    projectile_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (utils.Projectile, Parse_Error) {
    speed, speed_is_ok := required_f64(projectile_mapping, "speed")
    if !speed_is_ok {
        return {}, invalid_format("'speed' is missing or must be a number")
    }

    lifetime, lifetime_is_ok := required_f64(projectile_mapping, "lifetime")
    if !lifetime_is_ok {
        return {}, invalid_format("'lifetime' is missing or must be a number")
    }

    trajectory_name, trajectory_is_ok := required_string(projectile_mapping, "trajectory")
    if !trajectory_is_ok {
        return {}, invalid_format("'trajectory' is missing or must be a string")
    }

    trajectory: utils.Trajectory
    switch trajectory_name {
    case "straight":
        trajectory = .STRAIGHT
    case "ballistic":
        trajectory = .BALLISTIC
    case:
        return {}, invalid_format(strings.concatenate(
            {"unsupported trajectory: ", trajectory_name},
            allocator,
        ))
    }

    hitbox_mapping, hitbox_ok := required_mapping(projectile_mapping, "hitbox")
    if !hitbox_ok {
        return {}, invalid_format("'hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_mapping, allocator)
    if hitbox_err.type != .NONE {
        return {}, hitbox_err
    }

    return utils.Projectile{
        speed = f32(speed),
        lifetime = f32(lifetime),
        trajectory = trajectory,
        hitbox = hitbox,
    }, {}
}

@(private="file")
parse_weapon_hitbox :: proc(
    hitbox_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (utils.Hitbox, Parse_Error) {
    type_name, type_is_ok := required_string(hitbox_mapping, "type")
    if !type_is_ok {
        return {}, invalid_format("'hitbox.type' is missing or must be a string")
    }

    switch type_name {
    case "circle":
        radius, radius_is_f64 := required_f64(hitbox_mapping, "radius")
        if !radius_is_f64 {
            return {}, invalid_format("'hitbox.radius' is missing or must be a number")
        }
        return utils.Circle_Hitbox{radius = f32(radius)}, {}

    case "arc":
        width, width_is_f64 := required_f64(hitbox_mapping, "width")
        if !width_is_f64 {
            return {}, invalid_format("'hitbox.width' is missing or must be a number")
        }

        height, height_is_f64 := required_f64(hitbox_mapping, "height")
        if !height_is_f64 {
            return {}, invalid_format("'hitbox.height' is missing or must be a number")
        }

        offset_values, offset_ok := required_array(hitbox_mapping, "offset")
        if !offset_ok || len(offset_values) != 2 {
            return {}, invalid_format("'hitbox.offset' must be a two-number sequence")
        }

        offset: [2]f32
        for i in 0..<2 {
            offset_value_number, is_f64 := offset_values[i].(f64)
            if !is_f64 {
                return {}, invalid_format("'hitbox.offset' must be a two-number sequence")
            }
            offset[i] = f32(offset_value_number)
        }

        return utils.Arc_Hitbox{
            width = f32(width),
            height = f32(height),
            offset = offset,
        }, {}

    case:
        return {}, invalid_format(strings.concatenate(
            {"unsupported hitbox type: ", type_name},
            allocator,
        ))
    }
}

@(private="file")
parse_weapon_explosion :: proc(
    explosion_mapping: map[string]data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (utils.Explosion, Parse_Error) {
    trigger_name, trigger_is_ok := required_string(explosion_mapping, "trigger")
    if !trigger_is_ok {
        return {}, invalid_format("'stats.explosion.trigger' is missing or must be a string")
    }
    if trigger_name != "timer" {
        return {}, invalid_format(strings.concatenate(
            {"unsupported explosion trigger: ", trigger_name},
            allocator,
        ))
    }

    timer, timer_is_ok := required_f64(explosion_mapping, "timer")
    if !timer_is_ok {
        return {}, invalid_format("'stats.explosion.timer' is missing or must be a number")
    }

    mode_name, mode_is_ok := required_string(explosion_mapping, "mode")
    if !mode_is_ok || mode_name != "instant" {
        return {}, invalid_format("'stats.explosion.mode' must be 'instant'")
    }

    effect_name, effect_is_ok := required_string(explosion_mapping, "effect")
    if !effect_is_ok || effect_name != "damage" {
        return {}, invalid_format("'stats.explosion.effect' must be 'damage'")
    }

    affects_owner, affects_owner_is_ok := required_bool(explosion_mapping, "affects_owner")
    if !affects_owner_is_ok {
        return {}, invalid_format("'stats.explosion.affects_owner' is missing or must be a boolean")
    }

    hitbox_mapping, hitbox_ok := required_mapping(explosion_mapping, "hitbox")
    if !hitbox_ok {
        return {}, invalid_format("'stats.explosion.hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_mapping, allocator)
    if hitbox_err.type != .NONE {
        return {}, hitbox_err
    }

    return utils.Explosion{
        trigger = .TIMER,
        timer = f32(timer),
        mode = .INSTANT,
        hitbox = hitbox,
        effect = .DAMAGE,
        affects_owner = affects_owner,
    }, {}
}