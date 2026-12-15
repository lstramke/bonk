package characters

import "../armor"
import "../utils"

Character_Stats :: struct {
    movement_speed:      f64,
    health:              f64,
    health_regeneration: f64,
    armor:               armor.Armor_Stats,
    damage_modifiers:    utils.Damage_Modifiers,
}

character_stats_equals :: proc(a, b: Character_Stats) -> bool {
    return a.movement_speed == b.movement_speed &&
        a.health == b.health &&
        a.health_regeneration == b.health_regeneration &&
        armor.armor_stats_equals(a.armor, b.armor) &&
        a.damage_modifiers == b.damage_modifiers
}
