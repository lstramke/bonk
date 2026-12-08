package weapons

import "../utils"

Melee_Weapon :: struct {
    using common: Weapon_Common,

    range: f64,
    hitbox: utils.Hitbox,
}