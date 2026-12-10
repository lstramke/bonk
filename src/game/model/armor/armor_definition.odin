package armor

import "../utils"

Armor_Definition :: struct {
    id:          string,
    display_name: string,
    description:  string,
    type:         Armor_Type,
    stats:        Armor_Stats,
    assets:       utils.Visual,
}

armor_definition_equals :: proc(a, b: Armor_Definition) -> bool {
    return a.id == b.id &&
        a.display_name == b.display_name &&
        a.description == b.description &&
        a.type == b.type &&
        armor_stats_equals(a.stats, b.stats) &&
        utils.visual_equals(a.assets, b.assets)
}
