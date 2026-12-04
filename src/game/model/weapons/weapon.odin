package weapons

Weapon :: union {
    Ranged_Weapon,
    Melee_Weapon,
    Explosive_Weapon,
}

get_weapon_id :: proc(weapon: ^Weapon) -> string {
    switch value in weapon {
    case Ranged_Weapon:
        return value.id
    case Melee_Weapon:
        return value.id
    case Explosive_Weapon:
        return value.id
    }
    
    return ""
}