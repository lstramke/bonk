package effects

Heal_Over_Time :: struct {
    using commons: Effect_Commons,
    amount_per_tick: f64,
    duration: f64,
}

clone_heal_over_time :: proc(
    original: ^Heal_Over_Time,
    amount_per_tick: f64,
    duration: f64,
) -> Heal_Over_Time {
    return Heal_Over_Time{
        commons = original^.commons,
        amount_per_tick = amount_per_tick,
        duration = duration,
    }
}
