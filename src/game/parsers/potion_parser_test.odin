#+feature dynamic-literals

package parsers

import "core:testing"
import "core:log"

import "../../data_loading"
import "../model/potions"
import "../model/effects"
import "../model/utils"
import "../registry"

@(private)
Potion_Testcase :: struct {
    description: string,
    document: ^data_loading.Document,
    effect_registry: ^registry.Effect_Registry,
    expected: potions.Potion,
    expected_error: Parse_Error_Type,
}

@(private="file")
make_potion_document :: proc(
    root: map[string]data_loading.DocumentValue,
) -> ^data_loading.Document {
    document := new(data_loading.Document, context.allocator)
    document.root = root
    return document
}

@(private="file")
make_test_effect_registry :: proc() -> registry.Effect_Registry {
    effect_registry := registry.create_effect_registry(context.allocator)
    test_assets := utils.Assets{
        visual = utils.Sprite{
            path = utils.Texture_Asset_Path("sprites/test.png"),
        },
    }

    heal : effects.Effect = effects.Instant_Heal{
        id = "test_heal",
        assets = test_assets,
        amount = 50,
    }

    slow : effects.Effect = effects.Speed_Modifier{
        id = "test_speed",
        assets = test_assets,
        multiplier = 1.5,
        duration = 10.0,
    }

    registry.register_effect(&effect_registry, &heal)
    registry.register_effect(&effect_registry, &slow)

    return effect_registry
}

@(test)
test_potion_parser :: proc(t: ^testing.T) {
    defer(free_all(context.allocator))

    effect_registry := make_test_effect_registry()
    area := utils.Hitbox(utils.Circle_Hitbox{
        radius = 60.0,
    })

    potion_testcases := []Potion_Testcase{
        {
            description = "Valid drink potion",
            document = make_potion_document({
                "id" = "healing_potion",
                "display_name" = "Trank der Heilung",
                "description" = "Stellt Lebenspunkte wieder her.",
                "type" = "drink",
                "stats" = map[string]data_loading.DocumentValue{
                    "use_time" = 1.0,
                    "target" = "self",
                    "effects" = []data_loading.DocumentValue{
                        {
                            "id" = "test_heal",
                        },
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "spritesheet" = "sprites/items/potions/test.png",
                    "animation" = map[string]data_loading.DocumentValue{
                        "use" = {
                            "frames" = []data_loading.DocumentValue{0, 1, 2, 3},
                            "fps" = 10,
                        },
                    },
                    "audio" = data_loading.Null{},
                },
            }),
            effect_registry = &effect_registry,
            expected = potions.Potion(potions.Potion_Drink{
                template = {
                    id = "healing_potion",
                    display_name = "Trank der Heilung",
                    description = "Stellt Lebenspunkte wieder her.",
                    use_time = 1.0,
                    target = .SELF,
                    area = nil,
                    effects = {
                        effects.Effect(effects.Instant_Heal{
                            id = "test_heal",
                            assets = utils.Assets{
                                visual = utils.Sprite{
                                    path = utils.Texture_Asset_Path("sprites/test.png"),
                                },
                            },
                            amount = 50,
                        }),
                    },
                    assets = utils.Assets{
                        visual = utils.Spritesheet{
                            path = utils.Texture_Asset_Path(
                                "sprites/items/potions/test.png",
                            ),
                            animations = {
                                "use" = utils.Animation{
                                    frames = {0, 1, 2, 3},
                                    fps = 10,
                                },
                            },
                        },
                        audio = utils.Audio{
                            clips = {},
                        },
                    },
                },
            }),
            expected_error = .NONE,
        },
        {
            description = "Valid throw potion",
            document = make_potion_document({
                "id" = "slowness_potion",
                "display_name" = "Trank der Verlangsamung",
                "description" = "Verlangsamt getroffene Gegner.",
                "type" = "throw",
                "stats" = map[string]data_loading.DocumentValue{
                    "use_time" = 1.0,
                    "target" = "area",
                    "area" = {
                        "type" = "circle",
                        "radius" = 60.0,
                    },
                    "projectile" = map[string]data_loading.DocumentValue{
                        "speed" = 450.0,
                        "lifetime" = 1.5,
                        "trajectory" = "ballistic",
                        "hitbox" = {
                            "type" = "circle",
                            "radius" = 30.0,
                        },
                    },
                    "effects" = []data_loading.DocumentValue{
                        {
                            "id" = "test_speed",
                        },
                    },
                },
                "assets" = map[string]data_loading.DocumentValue{
                    "spritesheet" = "sprites/items/potions/test_throw.png",
                    "animation" = map[string]data_loading.DocumentValue{
                        "use" = map[string]data_loading.DocumentValue{
                            "frames" = {0, 1, 2, 3},
                            "fps" = 10,
                        },
                        "impact" = map[string]data_loading.DocumentValue{
                            "frames" = {4, 5, 6, 7},
                            "fps" = 10,
                        },
                    },
                    "audio" = data_loading.Null{},
                },
            }),
            effect_registry = &effect_registry,
            expected = potions.Potion(potions.Potion_Throw{
                template = {
                    id = "slowness_potion",
                    display_name = "Trank der Verlangsamung",
                    description = "Verlangsamt getroffene Gegner.",
                    use_time = 1.0,
                    target = .AREA,
                    area = area,
                    effects = {
                        effects.Effect(effects.Speed_Modifier{
                            id = "test_speed",
                            assets = utils.Assets{
                                visual = utils.Sprite{
                                    path = utils.Texture_Asset_Path("sprites/test.png"),
                                },
                            },
                            multiplier = 1.5,
                            duration = 10.0,
                        }),
                    },
                    assets = utils.Assets{
                        visual = utils.Spritesheet{
                            path = utils.Texture_Asset_Path(
                                "sprites/items/potions/test_throw.png",
                            ),
                            animations = {
                                "use" = utils.Animation{
                                    frames = {0, 1, 2, 3},
                                    fps = 10,
                                },
                                "impact" = utils.Animation{
                                    frames = {4, 5, 6, 7},
                                    fps = 10,
                                },
                            },
                        },
                        audio = utils.Audio{clips = {}},
                    },
                },
                projectile = {
                    speed = 450.0,
                    lifetime = 1.5,
                    trajectory = .BALLISTIC,
                    hitbox = utils.Hitbox(utils.Circle_Hitbox{radius = 30.0}),
                },
            }),
            expected_error = .NONE,
        },
        {
            description = "Missing potion id",
            document = make_potion_document({
                "display_name" = "Trank ohne ID",
                "description" = "Fehlende ID.",
                "type" = "drink",
                "stats" = {
                    "use_time" = 1.0,
                    "target" = "self",
                    "effects" = {},
                },
                "assets" = {
                    "spritesheet" = "sprites/items/potions/test.png",
                },
            }),
            effect_registry = &effect_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "Missing display name",
            document = make_potion_document({
                "id" = "missing_name",
                "description" = "Fehlender Display Name.",
                "type" = "drink",
                "stats" = {
                    "use_time" = 1.0,
                    "target" = "self",
                    "effects" = {},
                },
                "assets" = {
                    "spritesheet" = "sprites/items/potions/test.png",
                },
            }),
            effect_registry = &effect_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "Missing assets",
            document = make_potion_document({
                "id" = "missing_assets",
                "display_name" = "Trank ohne Assets",
                "description" = "Fehlende Assets.",
                "type" = "drink",
                "stats" = {
                    "use_time" = 1.0,
                    "target" = "self",
                    "effects" = {},
                },
            }),
            effect_registry = &effect_registry,
            expected_error = .INVALID_FORMAT,
        },
        {
            description = "Unknown effect reference",
            document = make_potion_document({
                "id" = "unknown_effect",
                "display_name" = "Trank mit unbekanntem Effekt",
                "description" = "Referenziert einen nicht registrierten Effekt.",
                "type" = "drink",
                "stats" = map[string]data_loading.DocumentValue{
                    "use_time" = 1.0,
                    "target" = "self",
                    "effects" = []data_loading.DocumentValue{
                        {
                            "id" = "does_not_exist",
                        },
                    },
                },
                "assets" = {
                    "spritesheet" = "sprites/items/potions/test.png",
                },
            }),
            effect_registry = &effect_registry,
            expected_error = .INVALID_FORMAT,
        },
    }

    for testcase in potion_testcases {
        potion, parse_error := parse_potion(
            testcase.document, 
            testcase.effect_registry, 
            context.allocator
        )

        if !testing.expect_value(t, parse_error.type, testcase.expected_error) {
            log.errorf(
                "%s: unexpected error: %s",
                testcase.description,
                parse_error.message,
            )
            continue
        }

        if testcase.expected_error == .NONE {
            testing.expect(
                t,
                potions.potion_equals(potion, testcase.expected),
                testcase.description,
            )
        }
    }
}
