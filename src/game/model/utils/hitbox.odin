package utils

Hitbox :: union {
    Circle_Hitbox,
    Arc_Hitbox
}

Circle_Hitbox :: struct {
    radius: f64,
}

Arc_Hitbox :: struct {
    width: f64,
    height: f64,
    offset: [2]f64,
}
