#+feature dynamic-literals

package effects

import "core:testing"
import "../utils"

@(private)
Effect_Instance_Testcase :: struct {
    description: string,
    definition: Effect,
    expected: Effect_Instance,
}

@(test)
test_effect_instance_factory :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    test_assets := utils.Assets{
        visual = utils.Sprite{path = "sprites/test.png"},
    }

    testcases := []Effect_Instance_Testcase{
        {
            description = "instant heal",
            definition = Instant_Heal{
                id = "test_heal",
                assets = test_assets,
                amount = 40,
            },
            expected = Instant_Heal_Instance{
                visual_path = "sprites/test.png",
                amount = 40,
            },
        },
        {
            description = "instant heal with configured amount",
            definition = Instant_Heal{
                id = "test_heal",
                assets = test_assets,
                amount = 25,
            },
            expected = Instant_Heal_Instance{
                visual_path = "sprites/test.png",
                amount = 25,
            },
        },
        {
            description = "heal over time",
            definition = Heal_Over_Time{
                id = "test_hot",
                assets = test_assets,
                amount_per_tick = 5,
                duration = 10,
            },
            expected = Heal_Over_Time_Instance{
                visual_path = "sprites/test.png",
                amount_per_tick = 5,
                duration = 10,
                elapsed = 0,
            },
        },
        {
            description = "speed modifier",
            definition = Speed_Modifier{
                id = "test_speed",
                assets = test_assets,
                multiplier = 1.5,
                duration = 8,
            },
            expected = Speed_Modifier_Instance{
                visual_path = "sprites/test.png",
                multiplier = 1.5,
                duration = 8,
                elapsed = 0,
            },
        },
    }

    for &testcase in testcases {
        definition_before := testcase.definition
        instance := create_effect_instance(&testcase.definition, context.allocator)

        testing.expect(
            t,
            effect_instance_equals(instance^, testcase.expected),
            testcase.description,
        )
        testing.expect(
            t,
            effect_equals(testcase.definition, definition_before),
            "factory modified the source definition",
        )
    }
}