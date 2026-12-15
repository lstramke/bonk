package roles

Role_Definition :: struct {
    id:               string,
    display_name:     string,
    description:      string,
    loot_preferences: Role_Loot_Preferences,
}

role_definition_equals :: proc(a, b: Role_Definition) -> bool {
    return a.id == b.id &&
        a.display_name == b.display_name &&
        a.description == b.description &&
        role_loot_preferences_equals(a.loot_preferences, b.loot_preferences)
}
