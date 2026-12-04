#+feature dynamic-literals

package parsers

import "core:testing"
import "../../data_loading"
import "../model/utils"
import "../model/weapons"

@(private="file")
Weapon_Test_Case :: struct {
    name: string,
    document: data_loading.Document,
    expected: weapons.Weapon,
}

@(private="file")
Weapon_Error_Test_Case :: struct {
    name: string,
    weapon_type: string,
    path: [3]string,
    replacement: data_loading.DocumentValue,
    remove: bool,
    empty_document: bool,
    expected_parse_error: Parse_Error_Type,
    expected_message: string,
}

@(test)
test_parse_weapon_supported_types :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Weapon_Test_Case {
        {
            name = "melee",
            document = weapon_test_document(
                "melee",
                weapon_test_stats(
                    "swing",
                    {
                        "range" = f64(70),
                        "hitbox" = map[string]data_loading.DocumentValue{
                            "type" = "arc",
                            "width" = f64(60),
                            "height" = f64(45),
                            "offset" = []data_loading.DocumentValue{f64(35), f64(0)},
                        },
                    },
                ),
            ),
            expected = weapons.Melee_Weapon{
                common = weapon_test_expected_common(.SWING),
                range = 70,
                hitbox = utils.Arc_Hitbox{
                    width = 60,
                    height = 45,
                    offset = [2]f32{35, 0},
                },
            },
        },
        {
            name = "ranged",
            document = weapon_test_document(
                "range",
                weapon_test_stats(
                    "single",
                    {
                        "range" = f64(600),
                        "projectile" = map[string]data_loading.DocumentValue{
                            "speed" = f64(600),
                            "lifetime" = f64(1.0),
                            "trajectory" = "straight",
                            "hitbox" = map[string]data_loading.DocumentValue{
                                "type" = "circle",
                                "radius" = f64(2),
                            },
                        },
                    },
                ),
            ),
            expected = weapons.Ranged_Weapon{
                common = weapon_test_expected_common(.SINGLE),
                range = 600,
                projectile = utils.Projectile{
                    speed = 600,
                    lifetime = 1,
                    trajectory = .STRAIGHT,
                    hitbox = utils.Circle_Hitbox{radius = 2},
                },
            },
        },
        {
            name = "explosive",
            document = weapon_test_document(
                "explosive",
                weapon_test_stats(
                    "single",
                    {
                        "range" = f64(450),
                        "delivery" = map[string]data_loading.DocumentValue{
                            "speed" = f64(350),
                            "lifetime" = f64(2.0),
                            "trajectory" = "ballistic",
                            "hitbox" = map[string]data_loading.DocumentValue{
                                "type" = "circle",
                                "radius" = f64(6),
                            },
                        },
                        "explosion" = map[string]data_loading.DocumentValue{
                            "trigger" = "timer",
                            "timer" = f64(2.0),
                            "mode" = "instant",
                            "hitbox" = map[string]data_loading.DocumentValue{
                                "type" = "circle",
                                "radius" = f64(100),
                            },
                            "effect" = "damage",
                            "affects_owner" = true,
                        },
                    },
                ),
            ),
            expected = weapons.Explosive_Weapon{
                common = weapon_test_expected_common(.SINGLE),
                range = 450,
                delivery = utils.Projectile{
                    speed = 350,
                    lifetime = 2,
                    trajectory = .BALLISTIC,
                    hitbox = utils.Circle_Hitbox{radius = 6},
                },
                explosion = utils.Explosion{
                    trigger = .TIMER,
                    timer = 2,
                    mode = .INSTANT,
                    hitbox = utils.Circle_Hitbox{radius = 100},
                    effect = .DAMAGE,
                    affects_owner = true,
                },
            },
        },
    }

    for testcase in testcases {
        document := testcase.document
        weapon, parse_err := parse_weapon(&document, context.allocator)
        if !testing.expect_value(t, parse_err.type, .NONE) {
            continue
        }
        testing.expect(t, weapon_equals(weapon, testcase.expected), testcase.name)
    }
}

@(test)
test_parse_weapon_errors :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Weapon_Error_Test_Case {
        {
            name = "empty_document",
            weapon_type = "melee",
            empty_document = true,
            expected_parse_error = .EMPTY_DOCUMENT,
            expected_message = "weapon document is empty",
        },
        {
            name = "missing_id",
            weapon_type = "melee",
            path = {"id", "", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "field 'id' is missing or must be a string",
        },
        {
            name = "missing_type",
            weapon_type = "melee",
            path = {"type", "", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "field 'type' is missing or must be a string",
        },
        {
            name = "unsupported_type",
            weapon_type = "melee",
            path = {"type", "", ""},
            replacement = "unsupported",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported weapon type: unsupported",
        },
        {
            name = "missing_display_name",
            weapon_type = "melee",
            path = {"display_name", "", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "field 'display_name' is missing or must be a string",
        },
        {
            name = "missing_description",
            weapon_type = "melee",
            path = {"description", "", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "field 'description' is missing or must be a string",
        },
        {
            name = "missing_range",
            weapon_type = "melee",
            path = {"stats", "range", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.range' is missing or must be a number",
        },
        {
            name = "integer_range",
            weapon_type = "melee",
            path = {"stats", "range", ""},
            replacement = i64(70),
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.range' is missing or must be a number",
        },
        {
            name = "unsupported_damage_type",
            weapon_type = "melee",
            path = {"damage_type", "", ""},
            replacement = []data_loading.DocumentValue{"fire"},
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported damage type: fire",
        },
        {
            name = "missing_damage",
            weapon_type = "melee",
            path = {"stats", "damage", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "field 'stats.damage' is missing or must be a mapping",
        },
        {
            name = "unsupported_attack_mode",
            weapon_type = "melee",
            path = {"stats", "attack", "mode"},
            replacement = "unsupported",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported attack mode: unsupported",
        },
        {
            name = "missing_attack_cooldown",
            weapon_type = "melee",
            path = {"stats", "attack", "cooldown"},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.attack.cooldown' is missing or must be a number",
        },
        {
            name = "missing_spritesheet",
            weapon_type = "melee",
            path = {"assets", "spritesheet", ""},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'assets.spritesheet' is missing or must be a string",
        },
        {
            name = "invalid_animation_frames",
            weapon_type = "melee",
            path = {"assets", "animations", "attack"},
            replacement = map[string]data_loading.DocumentValue{
                "frames" = "not a sequence",
                "fps" = i64(10),
            },
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "animation 'attack' frames must be a non-empty sequence",
        },
        {
            name = "float_fps",
            weapon_type = "melee",
            path = {"assets", "animations", "attack"},
            replacement = map[string]data_loading.DocumentValue{
                "frames" = []data_loading.DocumentValue{i64(1), i64(2)},
                "fps" = f64(10),
            },
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "animation 'attack' fps must be an integer",
        },
        {
            name = "invalid_audio_clip",
            weapon_type = "melee",
            path = {"assets", "audio", "attack"},
            replacement = i64(10),
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'assets.audio' clip paths must be strings",
        },
        {
            name = "unsupported_melee_hitbox",
            weapon_type = "melee",
            path = {"stats", "hitbox", "type"},
            replacement = "rectangle",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported hitbox type: rectangle",
        },
        {
            name = "invalid_melee_hitbox_offset",
            weapon_type = "melee",
            path = {"stats", "hitbox", "offset"},
            replacement = []data_loading.DocumentValue{f64(35)},
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'hitbox.offset' must be a two-number sequence",
        },
        {
            name = "missing_projectile_speed",
            weapon_type = "range",
            path = {"stats", "projectile", "speed"},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'speed' is missing or must be a number",
        },
        {
            name = "unsupported_projectile_trajectory",
            weapon_type = "range",
            path = {"stats", "projectile", "trajectory"},
            replacement = "orbiting",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported trajectory: orbiting",
        },
        {
            name = "unsupported_explosion_trigger",
            weapon_type = "explosive",
            path = {"stats", "explosion", "trigger"},
            replacement = "collision",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "unsupported explosion trigger: collision",
        },
        {
            name = "missing_explosion_timer",
            weapon_type = "explosive",
            path = {"stats", "explosion", "timer"},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.timer' is missing or must be a number",
        },
        {
            name = "invalid_explosion_mode",
            weapon_type = "explosive",
            path = {"stats", "explosion", "mode"},
            replacement = "delayed",
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.mode' must be 'instant'",
        },
        {
            name = "missing_affects_owner",
            weapon_type = "explosive",
            path = {"stats", "explosion", "affects_owner"},
            remove = true,
            expected_parse_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.affects_owner' is missing or must be a boolean",
        },
    }

    for testcase in testcases {
        document := weapon_test_valid_document(testcase.weapon_type)
        if testcase.empty_document {
            document = {}
        } else {
            mutated := weapon_test_mutate_document(
                &document,
                testcase.path,
                testcase.replacement,
                testcase.remove,
            )
            if !testing.expect(t, mutated, testcase.name) {
                continue
            }
        }

        _, parse_err := parse_weapon(&document, context.allocator)
        testing.expect_value(t, parse_err.type, testcase.expected_parse_error)
        testing.expect_value(t, parse_err.message, testcase.expected_message)
    }
}

@(private="file")
weapon_test_valid_document :: proc(weapon_type: string) -> data_loading.Document {
    offset := []data_loading.DocumentValue{f64(35), f64(0)}
    type_specific := map[string]data_loading.DocumentValue{
        "range" = f64(70),
        "hitbox" = map[string]data_loading.DocumentValue{
            "type" = "arc",
            "width" = f64(60),
            "height" = f64(45),
            "offset" = offset,
        },
        "projectile" = map[string]data_loading.DocumentValue{
            "speed" = f64(600),
            "lifetime" = f64(1.0),
            "trajectory" = "straight",
            "hitbox" = map[string]data_loading.DocumentValue{
                "type" = "circle",
                "radius" = f64(2),
            },
        },
        "delivery" = map[string]data_loading.DocumentValue{
            "speed" = f64(350),
            "lifetime" = f64(2.0),
            "trajectory" = "ballistic",
            "hitbox" = map[string]data_loading.DocumentValue{
                "type" = "circle",
                "radius" = f64(6),
            },
        },
        "explosion" = map[string]data_loading.DocumentValue{
            "trigger" = "timer",
            "timer" = f64(2.0),
            "mode" = "instant",
            "hitbox" = map[string]data_loading.DocumentValue{
                "type" = "circle",
                "radius" = f64(100),
            },
            "effect" = "damage",
            "affects_owner" = true,
        },
    }

    return weapon_test_document(
        weapon_type,
        weapon_test_stats("single", type_specific),
    )
}

@(private="file")
weapon_test_stats :: proc(
    attack_mode: string,
    type_specific: map[string]data_loading.DocumentValue,
) -> map[string]data_loading.DocumentValue {
    stats := map[string]data_loading.DocumentValue{
        "damage" = map[string]data_loading.DocumentValue{"physical" = f64(20)},
        "attack" = map[string]data_loading.DocumentValue{
            "mode" = attack_mode,
            "cooldown" = f64(0.5),
            "use_time" = f64(0),
        },
    }
    for key, value in type_specific {
        stats[key] = value
    }
    return stats
}

@(private="file")
weapon_test_document :: proc(
    weapon_type: string,
    stats: map[string]data_loading.DocumentValue,
) -> data_loading.Document {
    damage_types := make([]data_loading.DocumentValue, 1, context.allocator)
    damage_types[0] = "physical"

    frames := make([]data_loading.DocumentValue, 2, context.allocator)
    frames[0] = i64(1)
    frames[1] = i64(2)

    return data_loading.Document{
        root = {
            "id" = "test_weapon",
            "display_name" = "Test Weapon",
            "description" = "Weapon parser test",
            "type" = weapon_type,
            "damage_type" = damage_types,
            "stats" = stats,
            "assets" = map[string]data_loading.DocumentValue{
                "spritesheet" = "sprites/items/weapons/test.png",
                "animations" = map[string]data_loading.DocumentValue{
                    "attack" = map[string]data_loading.DocumentValue{
                        "frames" = frames,
                        "fps" = i64(10),
                    },
                },
                "audio" = map[string]data_loading.DocumentValue{
                    "attack" = "sounds/weapons/test.wav",
                },
            },
        },
    }
}

@(private="file")
weapon_test_mutate_document :: proc(
    document: ^data_loading.Document,
    path: [3]string,
    replacement: data_loading.DocumentValue,
    remove: bool,
) -> bool {
    if len(path[0]) == 0 {
        return true
    }
    if len(path[1]) == 0 {
        if remove {
            delete_key(&document.root, path[0])
        } else {
            document.root[path[0]] = replacement
        }
        return true
    }

    first_value, first_exists := document.root[path[0]]
    first, first_is_mapping := first_value.(map[string]data_loading.DocumentValue)
    if !first_exists || !first_is_mapping {
        return false
    }
    if len(path[2]) == 0 {
        if remove {
            delete_key(&first, path[1])
        } else {
            first[path[1]] = replacement
        }
        return true
    }

    second_value, second_exists := first[path[1]]
    second, second_is_mapping := second_value.(map[string]data_loading.DocumentValue)
    if !second_exists || !second_is_mapping {
        return false
    }
    if remove {
        delete_key(&second, path[2])
    } else {
        second[path[2]] = replacement
    }
    return true
}

@(private="file")
weapon_test_expected_common :: proc(mode: weapons.Attack_Mode) -> weapons.Weapon_Common {
    frames := make([]int, 2, context.allocator)
    frames[0] = 1
    frames[1] = 2

    return weapons.Weapon_Common{
        id = "test_weapon",
        display_name = "Test Weapon",
        description = "Weapon parser test",
        damage = map[utils.Damage_Type]f64{.PHYSICAL = 20},
        attack = weapons.Attack{
            mode = mode,
            cooldown = 0.5,
            use_time = 0,
        },
        assets = utils.Assets{
            visual = utils.Spritesheet{
                path = "sprites/items/weapons/test.png",
                animations = map[string]utils.Animation{
                    "attack" = utils.Animation{frames = frames, fps = 10},
                },
            },
            audio = utils.Audio{
                clips = map[string]string{
                    "attack" = "sounds/weapons/test.wav",
                },
            },
        },
    }
}

@(private="file")
weapon_equals :: proc(a, b: weapons.Weapon) -> bool {
    switch av in a {
    case weapons.Melee_Weapon:
        bv, ok := b.(weapons.Melee_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            hitbox_equals(av.hitbox, bv.hitbox)
    case weapons.Ranged_Weapon:
        bv, ok := b.(weapons.Ranged_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            projectile_equals(av.projectile, bv.projectile)
    case weapons.Explosive_Weapon:
        bv, ok := b.(weapons.Explosive_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            projectile_equals(av.delivery, bv.delivery) &&
            explosion_equals(av.explosion, bv.explosion)
    }
    return false
}

@(private="file")
weapon_common_equals :: proc(a, b: weapons.Weapon_Common) -> bool {
    if a.id != b.id ||
        a.display_name != b.display_name ||
        a.description != b.description ||
        a.attack != b.attack ||
        len(a.damage) != len(b.damage) {
        return false
    }
    for damage_type, amount in a.damage {
        other_amount, exists := b.damage[damage_type]
        if !exists || amount != other_amount {
            return false
        }
    }
    return assets_equals(a.assets, b.assets)
}

@(private="file")
assets_equals :: proc(a, b: utils.Assets) -> bool {
    return visual_equals(a.visual, b.visual) && audio_equals(a.audio, b.audio)
}

@(private="file")
visual_equals :: proc(a, b: utils.Visual) -> bool {
    switch av in a {
    case utils.Sprite:
        bv, ok := b.(utils.Sprite)
        return ok && av.path == bv.path
    case utils.Spritesheet:
        bv, ok := b.(utils.Spritesheet)
        if !ok || av.path != bv.path || len(av.animations) != len(bv.animations) {
            return false
        }
        for name, animation in av.animations {
            other_animation, exists := bv.animations[name]
            if !exists || !animation_equals(animation, other_animation) {
                return false
            }
        }
        return true
    }
    return false
}

@(private="file")
animation_equals :: proc(a, b: utils.Animation) -> bool {
    if a.fps != b.fps || len(a.frames) != len(b.frames) {
        return false
    }
    for i in 0..<len(a.frames) {
        if a.frames[i] != b.frames[i] {
            return false
        }
    }
    return true
}

@(private="file")
audio_equals :: proc(a, b: utils.Audio) -> bool {
    if len(a.clips) != len(b.clips) {
        return false
    }
    for name, path in a.clips {
        other_path, exists := b.clips[name]
        if !exists || path != other_path {
            return false
        }
    }
    return true
}

@(private="file")
projectile_equals :: proc(a, b: utils.Projectile) -> bool {
    return a.speed == b.speed &&
        a.lifetime == b.lifetime &&
        a.trajectory == b.trajectory &&
        hitbox_equals(a.hitbox, b.hitbox)
}

@(private="file")
explosion_equals :: proc(a, b: utils.Explosion) -> bool {
    return a.trigger == b.trigger &&
        a.timer == b.timer &&
        a.mode == b.mode &&
        hitbox_equals(a.hitbox, b.hitbox) &&
        a.effect == b.effect &&
        a.affects_owner == b.affects_owner
}

@(private="file")
hitbox_equals :: proc(a, b: utils.Hitbox) -> bool {
    switch av in a {
    case utils.Circle_Hitbox:
        bv, ok := b.(utils.Circle_Hitbox)
        return ok && av.radius == bv.radius
    case utils.Arc_Hitbox:
        bv, ok := b.(utils.Arc_Hitbox)
        return ok &&
            av.width == bv.width &&
            av.height == bv.height &&
            av.offset == bv.offset
    }
    return false
}
