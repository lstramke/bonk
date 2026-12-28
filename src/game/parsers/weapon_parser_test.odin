#+feature dynamic-literals

package parsers

import "core:slice"
import "core:testing"
import "../../data_loading"
import "../model/utils"
import "../model/weapons"

@(private="file")
Doc_Value :: data_loading.DocumentValue

@(private="file")
Doc_Map :: map[string]Doc_Value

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
    path: []string,
    replacement: Doc_Value,
    remove: bool,
    empty_document: bool,
    expected_error: Parse_Error_Type,
    expected_message: string,
}

@(test)
test_parse_weapon_supported_types :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Weapon_Test_Case{
        {
            name = "melee",
            document = make_melee_doc(),
            expected = weapons.Melee_Weapon{
                common = make_expected_common(.SWING),
                range = 70,
                hitbox = utils.Arc_Hitbox{
                    width = 60,
                    height = 45,
                    offset = [2]f64{35, 0},
                },
            },
        },
        {
            name = "ranged",
            document = make_ranged_doc(),
            expected = weapons.Ranged_Weapon{
                common = make_expected_common(.SINGLE),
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
            document = make_explosive_doc(),
            expected = weapons.Explosive_Weapon{
                common = make_expected_common(.SINGLE),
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
        if !testing.expectf(
            t,
            parse_err.type == .NONE,
            "%s: unexpected parse error %v (%s)",
            testcase.name,
            parse_err.type,
            parse_err.message,
        ) {
            continue
        }
        testing.expect(t, weapons.weapon_equals(weapon, testcase.expected), testcase.name)
    }
}

@(test)
test_parse_weapon_errors :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Weapon_Error_Test_Case{
        {
            name = "empty_document",
            weapon_type = "melee",
            empty_document = true,
            expected_error = .EMPTY_DOCUMENT,
            expected_message = "weapon document is empty",
        },
        {
            name = "missing_id",
            weapon_type = "melee",
            path = {"id"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'id' is missing or must be a string",
        },
        {
            name = "missing_type",
            weapon_type = "melee",
            path = {"type"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'type' is missing or must be a string",
        },
        {
            name = "unsupported_type",
            weapon_type = "melee",
            path = {"type"},
            replacement = "unsupported",
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported weapon type: unsupported",
        },
        {
            name = "missing_display_name",
            weapon_type = "melee",
            path = {"display_name"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'display_name' is missing or must be a string",
        },
        {
            name = "missing_description",
            weapon_type = "melee",
            path = {"description"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'description' is missing or must be a string",
        },
        {
            name = "missing_range",
            weapon_type = "melee",
            path = {"stats", "range"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.range' is missing or must be a number",
        },
        {
            name = "integer_range",
            weapon_type = "melee",
            path = {"stats", "range"},
            replacement = i64(70),
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.range' is missing or must be a number",
        },
        {
            name = "unsupported_damage_type",
            weapon_type = "melee",
            path = {"damage_type"},
            replacement = doc_slice("fire"),
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported damage type: fire",
        },
        {
            name = "missing_damage",
            weapon_type = "melee",
            path = {"stats", "damage"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "field 'stats.damage' is missing or must be a mapping",
        },
        {
            name = "unsupported_attack_mode",
            weapon_type = "melee",
            path = {"stats", "attack", "mode"},
            replacement = "unsupported",
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported attack mode: unsupported",
        },
        {
            name = "missing_attack_cooldown",
            weapon_type = "melee",
            path = {"stats", "attack", "cooldown"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.attack.cooldown' is missing or must be a number",
        },
        {
            name = "missing_spritesheet",
            weapon_type = "melee",
            path = {"assets", "spritesheet"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.spritesheet' is missing or must be a string",
        },
        {
            name = "invalid_animation_frames",
            weapon_type = "melee",
            path = {"assets", "animations", "attack"},
            replacement = Doc_Map{
                "frames" = "not a sequence",
                "fps" = i64(10),
            },
            expected_error = .INVALID_FORMAT,
            expected_message = "animation 'attack' frames must be a non-empty sequence",
        },
        {
            name = "float_fps",
            weapon_type = "melee",
            path = {"assets", "animations", "attack"},
            replacement = Doc_Map{
                "frames" = doc_slice(i64(1), i64(2)),
                "fps" = f64(10),
            },
            expected_error = .INVALID_FORMAT,
            expected_message = "animation 'attack' fps must be an integer",
        },
        {
            name = "invalid_audio_clip",
            weapon_type = "melee",
            path = {"assets", "audio", "attack"},
            replacement = i64(10),
            expected_error = .INVALID_FORMAT,
            expected_message = "'assets.audio' clip paths must be strings",
        },
        {
            name = "unsupported_melee_hitbox",
            weapon_type = "melee",
            path = {"stats", "hitbox", "type"},
            replacement = "rectangle",
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported hitbox type: rectangle",
        },
        {
            name = "invalid_melee_hitbox_offset",
            weapon_type = "melee",
            path = {"stats", "hitbox", "offset"},
            replacement = doc_slice(f64(35)),
            expected_error = .INVALID_FORMAT,
            expected_message = "'hitbox.offset' must be a two-number sequence",
        },
        {
            name = "missing_projectile_speed",
            weapon_type = "range",
            path = {"stats", "projectile", "speed"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'speed' is missing or must be a number",
        },
        {
            name = "unsupported_projectile_trajectory",
            weapon_type = "range",
            path = {"stats", "projectile", "trajectory"},
            replacement = "orbiting",
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported trajectory: orbiting",
        },
        {
            name = "unsupported_explosion_trigger",
            weapon_type = "explosive",
            path = {"stats", "explosion", "trigger"},
            replacement = "collision",
            expected_error = .INVALID_FORMAT,
            expected_message = "unsupported explosion trigger: collision",
        },
        {
            name = "missing_explosion_timer",
            weapon_type = "explosive",
            path = {"stats", "explosion", "timer"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.timer' is missing or must be a number",
        },
        {
            name = "invalid_explosion_mode",
            weapon_type = "explosive",
            path = {"stats", "explosion", "mode"},
            replacement = "delayed",
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.mode' must be 'instant'",
        },
        {
            name = "missing_affects_owner",
            weapon_type = "explosive",
            path = {"stats", "explosion", "affects_owner"},
            remove = true,
            expected_error = .INVALID_FORMAT,
            expected_message = "'stats.explosion.affects_owner' is missing or must be a boolean",
        },
    }

    for testcase in testcases {
        document: data_loading.Document
        if !testcase.empty_document {
            document = make_valid_doc(testcase.weapon_type)
            mutated := mutate_mapping(
                &document.root,
                testcase.path,
                testcase.replacement,
                testcase.remove,
            )
            if !testing.expect(t, mutated, testcase.name) {
                continue
            }
        }

        _, parse_err := parse_weapon(&document, context.allocator)
        testing.expectf(
            t,
            parse_err.type == testcase.expected_error,
            "%s: expected error %v, got %v",
            testcase.name,
            testcase.expected_error,
            parse_err.type,
        )
        testing.expectf(
            t,
            parse_err.message == testcase.expected_message,
            "%s: expected message '%s', got '%s'",
            testcase.name,
            testcase.expected_message,
            parse_err.message,
        )
    }
}

@(private="file")
doc_slice :: proc(values: ..Doc_Value) -> []Doc_Value {
    return slice.clone(values, context.allocator)
}

@(private="file")
make_valid_doc :: proc(weapon_type: string) -> data_loading.Document {
    switch weapon_type {
    case "melee":
        return make_melee_doc()
    case "range":
        return make_ranged_doc()
    case "explosive":
        return make_explosive_doc()
    case:
        return make_melee_doc()
    }
}

@(private="file")
make_melee_doc :: proc() -> data_loading.Document {
    hitbox := Doc_Map{
        "type" = "arc",
        "width" = f64(60),
        "height" = f64(45),
        "offset" = doc_slice(f64(35), f64(0)),
    }
    return make_base_weapon_doc("melee", "swing", Doc_Map{
        "range" = f64(70),
        "hitbox" = hitbox,
    })
}

@(private="file")
make_ranged_doc :: proc() -> data_loading.Document {
    hitbox := Doc_Map{
        "type" = "circle",
        "radius" = f64(2),
    }
    projectile := Doc_Map{
        "speed" = f64(600),
        "lifetime" = f64(1.0),
        "trajectory" = "straight",
        "hitbox" = hitbox,
    }
    return make_base_weapon_doc("range", "single", Doc_Map{
        "range" = f64(600),
        "projectile" = projectile,
    })
}

@(private="file")
make_explosive_doc :: proc() -> data_loading.Document {
    delivery_hitbox := Doc_Map{
        "type" = "circle",
        "radius" = f64(6),
    }
    delivery := Doc_Map{
        "speed" = f64(350),
        "lifetime" = f64(2.0),
        "trajectory" = "ballistic",
        "hitbox" = delivery_hitbox,
    }
    explosion_hitbox := Doc_Map{
        "type" = "circle",
        "radius" = f64(100),
    }
    explosion := Doc_Map{
        "trigger" = "timer",
        "timer" = f64(2.0),
        "mode" = "instant",
        "hitbox" = explosion_hitbox,
        "effect" = "damage",
        "affects_owner" = true,
    }
    return make_base_weapon_doc("explosive", "single", Doc_Map{
        "range" = f64(450),
        "delivery" = delivery,
        "explosion" = explosion,
    })
}

@(private="file")
make_base_weapon_doc :: proc(
    weapon_type: string,
    attack_mode: string,
    extra_stats: Doc_Map,
) -> data_loading.Document {
    stats := Doc_Map{
        "damage" = Doc_Map{"physical" = f64(20)},
        "attack" = Doc_Map{
            "mode" = attack_mode,
            "cooldown" = f64(0.5),
            "use_time" = f64(0),
        },
    }
    for key, value in extra_stats {
        stats[key] = value
    }

    attack_anim := Doc_Map{
        "frames" = doc_slice(i64(1), i64(2)),
        "fps" = i64(10),
    }
    assets := Doc_Map{
        "spritesheet" = "sprites/items/weapons/test.png",
        "animations" = Doc_Map{"attack" = attack_anim},
        "audio" = Doc_Map{"attack" = "sounds/weapons/test.wav"},
    }

    return data_loading.Document{
        root = Doc_Map{
            "id" = "test_weapon",
            "display_name" = "Test Weapon",
            "description" = "Weapon parser test",
            "type" = weapon_type,
            "damage_type" = doc_slice("physical"),
            "stats" = stats,
            "assets" = assets,
        },
    }
}

@(private="file")
mutate_mapping :: proc(
    mapping: ^Doc_Map,
    path: []string,
    replacement: Doc_Value,
    remove: bool,
) -> bool {
    if len(path) == 0 {
        return true
    }

    key := path[0]
    if len(path) == 1 {
        if remove {
            delete_key(mapping, key)
        } else {
            mapping^[key] = replacement
        }
        return true
    }

    child_value, exists := mapping^[key]
    if !exists {
        return false
    }
    child_map, is_map := child_value.(Doc_Map)
    if !is_map {
        return false
    }
    if !mutate_mapping(&child_map, path[1:], replacement, remove) {
        return false
    }
    mapping^[key] = child_map
    return true
}

@(private="file")
make_expected_common :: proc(mode: weapons.Attack_Mode) -> weapons.Weapon_Common {
    frames := slice.clone([]int{1, 2}, context.allocator)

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
                path = utils.Texture_Asset_Path(
                    "sprites/items/weapons/test.png",
                ),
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
