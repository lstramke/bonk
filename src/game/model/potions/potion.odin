package potions

Potion :: union {
    Potion_Drink,
    Potion_Throw
}

get_potion_id :: proc(potion: ^Potion) -> string {
    switch value in potion {
    case Potion_Drink:
        return value.id
    case Potion_Throw:
        return value.id
    }
    
    return ""
}