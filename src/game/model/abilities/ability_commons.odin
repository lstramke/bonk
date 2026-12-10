package abilities

Ability_Commons :: struct {
    id: string,
    name: string,
    cooldown: f64,
}

ability_commons_equals :: proc(a, b: Ability_Commons) -> bool {
    return a.id == b.id &&
        a.name == b.name &&
        a.cooldown == b.cooldown
}
