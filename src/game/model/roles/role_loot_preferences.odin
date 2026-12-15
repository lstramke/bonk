package roles

Damage_Type_Weights :: struct {
    physical: f64,
    magic:    f64,
}

Weapon_Loot_Preferences :: struct {
    melee:     Damage_Type_Weights,
    range:     Damage_Type_Weights,
    explosive: Damage_Type_Weights,
}

Role_Loot_Preferences :: struct {
    weapons: Weapon_Loot_Preferences,
    armor:   Damage_Type_Weights,
    potions: f64,
}

role_loot_preferences_equals :: proc(a, b: Role_Loot_Preferences) -> bool {
    return a.weapons == b.weapons &&
        a.armor == b.armor &&
        a.potions == b.potions
}
