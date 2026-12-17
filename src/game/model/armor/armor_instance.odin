package armor

import "base:runtime"

Armor_Instance :: struct {
    id:    string,
    type:  Armor_Type,
    stats: Armor_Stats,
}

create_armor_instance :: proc(
    definition: ^Armor_Definition,
    allocator: runtime.Allocator,
) -> ^Armor_Instance {
    instance := new(Armor_Instance, allocator)
    instance^ = Armor_Instance{
        id = definition.id,
        type = definition.type,
        stats = definition.stats,
    }
    return instance
}
