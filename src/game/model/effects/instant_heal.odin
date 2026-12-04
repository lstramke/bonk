package effects

Instant_Heal :: struct {
    using commons: Effect_Commons,
    amount: f64,
}

clone_instant_heal :: proc(
    original: ^Instant_Heal,
    amount: f64,
) -> Instant_Heal {
    return Instant_Heal{
        commons = original^.commons,
        amount = amount,
    }
}
