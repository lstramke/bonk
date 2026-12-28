package effects

import "../utils"

Speed_Modifier_Instance :: struct {
    visual_path: string,
    multiplier: f64,
    duration: f64,
    elapsed: f64,
}

create_from_speed_modifier :: proc(definition: ^Speed_Modifier) -> Speed_Modifier_Instance {
    visual_path, has_visual_path := utils.get_visual_path(definition.assets.visual)
    assert(has_visual_path, "effect definition must have a visual asset")

    return Speed_Modifier_Instance{
        visual_path = visual_path,
        multiplier = definition.multiplier,
        duration = definition.duration,
        elapsed = 0,
    }
}
