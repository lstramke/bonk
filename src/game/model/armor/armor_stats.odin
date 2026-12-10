package armor

Armor_Stats :: struct {
    physical: f64,
    magic:    f64,
}

armor_stats_equals :: proc(a, b: Armor_Stats) -> bool {
    return a.physical == b.physical && a.magic == b.magic
}
