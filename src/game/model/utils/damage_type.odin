package utils

Damage_Type :: enum {
    PHYSICAL,
    MAGIC,
}

Damage_Type_Modifiers :: struct {
    physical: f64,
    magic:    f64,
}

Damage_Modifiers :: struct {
    melee:     Damage_Type_Modifiers,
    range:     Damage_Type_Modifiers,
    explosive: Damage_Type_Modifiers,
}

damage_type_from_string :: proc(value: string) -> (Damage_Type, bool) {
    switch value {
    case "physical":
        return .PHYSICAL, true
    case "magic":
        return .MAGIC, true
    case:
        return {}, false
    }
}