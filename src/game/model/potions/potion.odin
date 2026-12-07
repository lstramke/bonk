package potions

import "../utils"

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

potion_equals :: proc(a,b: Potion) -> bool {
    switch av in a {
        case Potion_Drink:
            bv, ok := b.(Potion_Drink)
            return ok && potion_commons_equals(av, bv)
        case Potion_Throw:
            bv, ok := b.(Potion_Throw)
            if !ok {
                return false
            }

            return potion_commons_equals(av, bv) && 
                utils.projectile_equals(av.projectile, bv.projectile)
    }
    return false
}
