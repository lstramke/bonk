package effects

import "../utils"

Instant_Heal_Instance :: struct {
    visual_path: string,
    amount: f64,
}

create_from_instant_heal :: proc(definition: ^Instant_Heal) -> Instant_Heal_Instance {
    visual_path, has_visual_path := utils.get_visual_path(definition.assets.visual)
    assert(has_visual_path, "effect definition must have a visual asset")

    return Instant_Heal_Instance{
        visual_path = visual_path,
        amount = definition.amount,
    }
}
