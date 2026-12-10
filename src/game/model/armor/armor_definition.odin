package armor

import "../utils"

Armor_Definition :: struct {
    id:          string,
    display_name: string,
    description:  string,
    type:         Armor_Type,
    stats:        Armor_Stats,
    assets:       utils.Assets,
}