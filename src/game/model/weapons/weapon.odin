package weapons

import "../utils"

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

weapon_equals :: proc(a, b: Weapon) -> bool {
    switch av in a {
    case Melee_Weapon:
        bv, ok := b.(Melee_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            utils.hitbox_equals(av.hitbox, bv.hitbox)
    case Ranged_Weapon:
        bv, ok := b.(Ranged_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            utils.projectile_equals(av.projectile, bv.projectile)
    case Explosive_Weapon:
        bv, ok := b.(Explosive_Weapon)
        return ok &&
            weapon_common_equals(av.common, bv.common) &&
            av.range == bv.range &&
            utils.projectile_equals(av.delivery, bv.delivery) &&
            utils.explosion_equals(av.explosion, bv.explosion)
    }
    return false
}