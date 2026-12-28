package effects

import "base:runtime"
import "../utils"

Instant_Heal_Instance :: struct {
    visual_path: string,
    amount: f64,
}

@(private)
create_from_instant_heal :: proc(
    definition: ^Instant_Heal,
    allocator: runtime.Allocator,
) -> ^Effect_Instance {
    visual_path, has_visual_path := utils.get_visual_path(definition.assets.visual)
    assert(has_visual_path, "effect definition must have a visual asset")

    instance := new(Effect_Instance, allocator)
    instance^ = Instant_Heal_Instance{
        visual_path = visual_path,
        amount = definition.amount,
    }
    return instance
}
