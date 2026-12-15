package characters

Character_Abilities :: struct {
    active_id:   string,
    passive_ids: []string,
}

Character_Equipment :: struct {
    starting_items: []string,
}

Character_Definition :: struct {
    id:           string,
    display_name: string,
    description:  string,
    role_id:      string,
    stats:        Character_Stats,
    abilities:    Character_Abilities,
    equipment:    Character_Equipment,
    collision:    Character_Collision,
    assets:       Character_Assets,
}

character_definition_equals :: proc(a, b: Character_Definition) -> bool {
    return a.id == b.id &&
        a.display_name == b.display_name &&
        a.description == b.description &&
        a.role_id == b.role_id &&
        character_stats_equals(a.stats, b.stats) &&
        a.abilities.active_id == b.abilities.active_id &&
        string_slice_equals(a.abilities.passive_ids, b.abilities.passive_ids) &&
        string_slice_equals(a.equipment.starting_items, b.equipment.starting_items) &&
        character_collision_equals(a.collision, b.collision) &&
        character_assets_equals(a.assets, b.assets)
}

string_slice_equals :: proc (a, b: []string) -> bool {
    if len(a) != len(b) {
        return false
    }

    for i in 0..<len(a) {
        if a[i] != b[i] {
            return false
        } 
    }

    return true
}