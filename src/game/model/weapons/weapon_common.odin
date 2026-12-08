package weapons

import "../utils"

Weapon_Common :: struct {
    id: string,
    display_name: string,
    description: string,
    damage: map[utils.Damage_Type]f64,
    attack: Attack,
    assets: utils.Assets
}

weapon_common_equals :: proc(a, b: Weapon_Common) -> bool {
    if a.id != b.id ||
        a.display_name != b.display_name ||
        a.description != b.description ||
        a.attack != b.attack ||
        len(a.damage) != len(b.damage) {
        return false
    }
    for damage_type, amount in a.damage {
        other_amount, exists := b.damage[damage_type]
        if !exists || amount != other_amount {
            return false
        }
    }
    return utils.assets_equals(a.assets, b.assets)
}