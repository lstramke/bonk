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
