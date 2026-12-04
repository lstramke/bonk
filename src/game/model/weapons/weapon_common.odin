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