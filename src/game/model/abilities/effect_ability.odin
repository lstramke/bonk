package abilities

import "../effects"

Effect_Ability :: struct {
    using commons: Ability_Commons,
    effects: []effects.Effect,
}
