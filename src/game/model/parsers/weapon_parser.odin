package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../../data_loading"
import "../utils"
import "../weapons"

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

    weapon_range, range_is_ok := weapon_required_number(document, "stats", "range")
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
    damage_types_value, has_damage_types := data_loading.get_path(document, "damage_type")
    if !has_damage_types {
        return {}, invalid_format("field 'damage_type' is missing or must be a sequence")
    }

    damage_types, is_sequence := damage_types_value.([]data_loading.DocumentValue)
    if !is_sequence || len(damage_types) == 0 {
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

    damage_value, has_damage := data_loading.get_path(document, "stats", "damage")
    if !has_damage {
        return {}, invalid_format("field 'stats.damage' is missing or must be a mapping")
    }

    damage_mapping, is_mapping := damage_value.(map[string]data_loading.DocumentValue)
    if !is_mapping {
        return {}, invalid_format("field 'stats.damage' must be a mapping")
    }

    damage := make(map[utils.Damage_Type]f64, allocator)
    for damage_type_name, damage_amount_value in damage_mapping {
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

        damage_amount, amount_is_ok := weapon_number_value(damage_amount_value)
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

    cooldown, cooldown_is_ok := weapon_required_number(document, "stats", "attack", "cooldown")
    if !cooldown_is_ok {
        return {}, invalid_format("'stats.attack.cooldown' is missing or must be a number")
    }

    use_time, use_time_is_ok := weapon_required_number(document, "stats", "attack", "use_time")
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

    animations_value, has_animations := data_loading.get_path(document, "assets", "animations")
    if !has_animations {
        return {}, invalid_format("'assets.animations' is missing or must be a mapping")
    }

    animations_mapping, animations_is_mapping :=
        animations_value.(map[string]data_loading.DocumentValue)
    if !animations_is_mapping {
        return {}, invalid_format("'assets.animations' must be a mapping")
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

        frames_value, has_frames := animation_mapping["frames"]
        if !has_frames {
            return {}, invalid_format(strings.concatenate(
                {"animation '", name, "' is missing 'frames'"},
                allocator,
            ))
        }
        frame_values, frames_are_sequence := frames_value.([]data_loading.DocumentValue)
        if !frames_are_sequence || len(frame_values) == 0 {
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
        fps_value, has_fps := animation_mapping["fps"]
        if has_fps {
            fps_number, fps_is_number := weapon_number_value(fps_value)
            if !fps_is_number {
                return {}, invalid_format(strings.concatenate(
                    {"animation '", name, "' fps must be a number"},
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

    audio_value, has_audio := data_loading.get_path(document, "assets", "audio")
    if !has_audio {
        return {}, invalid_format("'assets.audio' is missing or must be a mapping")
    }

    audio_mapping, audio_is_mapping := audio_value.(map[string]data_loading.DocumentValue)
    if !audio_is_mapping {
        return {}, invalid_format("'assets.audio' must be a mapping")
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
    hitbox_value, has_hitbox := data_loading.get_path(document, "stats", "hitbox")
    if !has_hitbox {
        return {}, invalid_format("'stats.hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_value, allocator)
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
    projectile, projectile_err := parse_weapon_projectile(document, "projectile", allocator)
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
    delivery, delivery_err := parse_weapon_projectile(document, "delivery", allocator)
    if delivery_err.type != .NONE {
        return {}, delivery_err
    }

    explosion, explosion_err := parse_weapon_explosion(document, allocator)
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
    document: ^data_loading.Document,
    key: string,
    allocator: runtime.Allocator,
) -> (utils.Projectile, Parse_Error) {
    speed, speed_is_ok := weapon_required_number(document, "stats", key, "speed")
    if !speed_is_ok {
        return {}, invalid_format("'speed' is missing or must be a number")
    }

    lifetime, lifetime_is_ok := weapon_required_number(document, "stats", key, "lifetime")
    if !lifetime_is_ok {
        return {}, invalid_format("'lifetime' is missing or must be a number")
    }

    trajectory_name, trajectory_is_ok := required_string(document, "stats", key, "trajectory")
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

    hitbox_value, has_hitbox := data_loading.get_path(document, "stats", key, "hitbox")
    if !has_hitbox {
        return {}, invalid_format(strings.concatenate(
            {"'stats.", key, ".hitbox' is missing or must be a mapping"},
            allocator,
        ))
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_value, allocator)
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
    hitbox_value: data_loading.DocumentValue,
    allocator: runtime.Allocator,
) -> (utils.Hitbox, Parse_Error) {
    hitbox_mapping, is_mapping := hitbox_value.(map[string]data_loading.DocumentValue)
    if !is_mapping {
        return {}, invalid_format("hitbox must be a mapping")
    }

    type_value, has_type := hitbox_mapping["type"]
    if !has_type {
        return {}, invalid_format("'hitbox.type' is missing or must be a string")
    }
    type_name, type_is_ok := type_value.(string)
    if !type_is_ok {
        return {}, invalid_format("'hitbox.type' is missing or must be a string")
    }

    switch type_name {
    case "circle":
        radius_value, has_radius := hitbox_mapping["radius"]
        radius, radius_is_number := weapon_number_value(radius_value)
        if !has_radius || !radius_is_number {
            return {}, invalid_format("'hitbox.radius' is missing or must be a number")
        }
        return utils.Circle_Hitbox{radius = f32(radius)}, {}

    case "arc":
        width_value, has_width := hitbox_mapping["width"]
        width, width_is_number := weapon_number_value(width_value)
        if !has_width || !width_is_number {
            return {}, invalid_format("'hitbox.width' is missing or must be a number")
        }

        height_value, has_height := hitbox_mapping["height"]
        height, height_is_number := weapon_number_value(height_value)
        if !has_height || !height_is_number {
            return {}, invalid_format("'hitbox.height' is missing or must be a number")
        }

        offset_value, has_offset := hitbox_mapping["offset"]
        if !has_offset {
            return {}, invalid_format("'hitbox.offset' is missing or must be a two-number sequence")
        }
        offset_values, offset_is_sequence := offset_value.([]data_loading.DocumentValue)
        if !offset_is_sequence || len(offset_values) != 2 {
            return {}, invalid_format("'hitbox.offset' must be a two-number sequence")
        }

        offset: [2]f32
        for i in 0..<2 {
            offset_value_number, is_number := weapon_number_value(offset_values[i])
            if !is_number {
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
    document: ^data_loading.Document,
    allocator: runtime.Allocator,
) -> (utils.Explosion, Parse_Error) {
    trigger_name, trigger_is_ok := required_string(document, "stats", "explosion", "trigger")
    if !trigger_is_ok {
        return {}, invalid_format("'stats.explosion.trigger' is missing or must be a string")
    }
    if trigger_name != "timer" {
        return {}, invalid_format(strings.concatenate(
            {"unsupported explosion trigger: ", trigger_name},
            allocator,
        ))
    }

    timer, timer_is_ok := weapon_required_number(document, "stats", "explosion", "timer")
    if !timer_is_ok {
        return {}, invalid_format("'stats.explosion.timer' is missing or must be a number")
    }

    mode_name, mode_is_ok := required_string(document, "stats", "explosion", "mode")
    if !mode_is_ok || mode_name != "instant" {
        return {}, invalid_format("'stats.explosion.mode' must be 'instant'")
    }

    effect_name, effect_is_ok := required_string(document, "stats", "explosion", "effect")
    if !effect_is_ok || effect_name != "damage" {
        return {}, invalid_format("'stats.explosion.effect' must be 'damage'")
    }

    affects_owner, affects_owner_is_ok := required_bool(
        document,
        "stats",
        "explosion",
        "affects_owner",
    )
    if !affects_owner_is_ok {
        return {}, invalid_format("'stats.explosion.affects_owner' is missing or must be a boolean")
    }

    hitbox_value, has_hitbox := data_loading.get_path(document, "stats", "explosion", "hitbox")
    if !has_hitbox {
        return {}, invalid_format("'stats.explosion.hitbox' is missing or must be a mapping")
    }
    hitbox, hitbox_err := parse_weapon_hitbox(hitbox_value, allocator)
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

@(private="file")
weapon_required_number :: proc(
    document: ^data_loading.Document,
    keys: ..string,
) -> (f64, bool) {
    value, exists := data_loading.get_path(document, ..keys)
    if !exists {
        return 0, false
    }
    return weapon_number_value(value)
}

@(private="file")
weapon_number_value :: proc(value: data_loading.DocumentValue) -> (f64, bool) {
    integer, is_i64 := value.(i64)
    if is_i64 {
        return f64(integer), true
    }

    number, is_f64 := value.(f64)
    if is_f64 {
        return number, true
    }

    return 0, false
}