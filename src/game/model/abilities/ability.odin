package abilities

import "../effects"

Ability :: union {
    Effect_Ability,
}

get_ability_id :: proc(ability: ^Ability) -> string {
    switch value in ability {
    case Effect_Ability:
        return value.id
    }

    return ""
}

ability_equals :: proc(a, b: Ability) -> bool {
    switch av in a {
    case Effect_Ability:
        bv, ok := b.(Effect_Ability)
        if !ok || !ability_commons_equals(av.commons, bv.commons) {
            return false
        }
        if len(av.effects) != len(bv.effects) {
            return false
        }
        for i in 0 ..< len(av.effects) {
            if !effects.effect_equals(av.effects[i], bv.effects[i]) {
                return false
            }
        }
        return true
    }

    return false
}
