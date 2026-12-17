package armor

import "core:testing"
import "../utils"

@(private="file")
Armor_Instance_Testcase :: struct {
    description: string,
    definition:  Armor_Definition,
    expected:    Armor_Instance,
}

@(test)
test_create_armor_instance :: proc(t: ^testing.T) {
    defer free_all(context.allocator)

    testcases := []Armor_Instance_Testcase{
        {
            description = "head armor",
            definition = Armor_Definition{
                id = "iron_helmet",
                type = .HEAD,
                stats = Armor_Stats{physical = 25, magic = 5},
                assets = utils.Sprite{path = "sprites/iron_helmet.png"},
            },
            expected = Armor_Instance{
                id = "iron_helmet",
                type = .HEAD,
                stats = Armor_Stats{physical = 25, magic = 5},
            },
        },
        {
            description = "body armor",
            definition = Armor_Definition{
                id = "iron_chestplate",
                type = .BODY,
                stats = Armor_Stats{physical = 40, magic = 10},
                assets = utils.Sprite{path = "sprites/iron_chestplate.png"},
            },
            expected = Armor_Instance{
                id = "iron_chestplate",
                type = .BODY,
                stats = Armor_Stats{physical = 40, magic = 10},
            },
        },
        {
            description = "feet armor",
            definition = Armor_Definition{
                id = "leather_boots",
                type = .FEET,
                stats = Armor_Stats{physical = 8, magic = 2},
                assets = utils.Sprite{path = "sprites/leather_boots.png"},
            },
            expected = Armor_Instance{
                id = "leather_boots",
                type = .FEET,
                stats = Armor_Stats{physical = 8, magic = 2},
            },
        },
    }

    for testcase in testcases {
        definition := testcase.definition
        instance := create_armor_instance(&definition, context.allocator)
        other_instance := create_armor_instance(&definition, context.allocator)

        testing.expect(
            t,
            armor_instance_equals(instance^, testcase.expected),
            testcase.description,
        )

        instance.id = "modified"
        instance.stats.physical = -1
        instance.stats.magic = -1

        testing.expect(
            t,
            armor_instance_equals(other_instance^, testcase.expected),
            testcase.description,
        )
        testing.expect(
            t,
            armor_definition_equals(definition, testcase.definition),
            testcase.description,
        )
    }
}
