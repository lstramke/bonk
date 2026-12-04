package effects

Speed_Modifier :: struct {
    using commons: Effect_Commons,
    multiplier: f64,
    duration: f64,
}

clone_speed_modifier :: proc(
    original: ^Speed_Modifier,
    multiplier: f64,
    duration: f64,
) -> Speed_Modifier {
    return Speed_Modifier{
        commons = original^.commons,
        multiplier = multiplier,
        duration = duration,
    }
}