package armor

Armor_Type :: enum {
    HEAD,
    BODY,
    FEET,
}

armor_type_from_string :: proc(value: string) -> (Armor_Type, bool) {
    switch value {
    case "head":
        return .HEAD, true
    case "body":
        return .BODY, true
    case "feet":
        return .FEET, true
    case:
        return {}, false
    }
}
