package utils

Damage_Type :: enum {
    PHYSICAL,
    MAGIC,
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