package potions

import "../effects"
import "../utils"

Potion_Commons :: struct {
    id: string,
    display_name: string,
    description: string,
    use_time: f64,
    target: Potion_Target,
    area: ^utils.Hitbox,
    effects: []effects.Effect,
    assets: utils.Assets
}

potion_commons_equals :: proc(a, b: Potion_Commons) -> bool {
    if a.id != b.id ||
       a.display_name != b.display_name ||
       a.description != b.description ||
       a.use_time != b.use_time ||
       a.target != b.target {
        return false
    }

    if a.area != nil && b.area != nil {
        if !utils.hitbox_equals(a.area^, b.area^) {
            return false
        }
    } else if a.area != b.area {
        return false
    }

    if len(a.effects) != len(b.effects) {
        return false
    }
    for i in 0 ..< len(a.effects) {
        if !effects.effect_equals(a.effects[i], b.effects[i]) {
            return false
        }
    }

    if !utils.assets_equals(a.assets, b.assets) {
        return false
    }

    return true
}
