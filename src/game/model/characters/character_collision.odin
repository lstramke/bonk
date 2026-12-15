package characters

Character_Collision :: struct {
    width:         i64,
    height:        i64,
    crouch_height: i64,
    pivot:         [2]i64,
}

character_collision_equals :: proc(a, b: Character_Collision) -> bool {
    return a.width == b.width &&
        a.height == b.height &&
        a.crouch_height == b.crouch_height &&
        a.pivot == b.pivot
}
