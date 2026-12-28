package effects

import "../utils"

Heal_Over_Time_Instance :: struct {
    visual_path: string,
    amount_per_tick: f64,
    duration: f64,
    elapsed: f64,
}

create_from_heal_over_time :: proc(definition: ^Heal_Over_Time) -> Heal_Over_Time_Instance {
    visual_path, has_visual_path := utils.get_visual_path(definition.assets.visual)
    assert(has_visual_path, "effect definition must have a visual asset")

    return Heal_Over_Time_Instance{
        visual_path = visual_path,
        amount_per_tick = definition.amount_per_tick,
        duration = definition.duration,
        elapsed = 0,
    }
}
