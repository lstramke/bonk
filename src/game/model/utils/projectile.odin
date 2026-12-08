package utils

Projectile :: struct {
    speed: f64,
    lifetime: f64,
    trajectory: Trajectory,
    hitbox: Hitbox,
}

Trajectory :: enum {
    STRAIGHT,
    BALLISTIC,
}

projectile_equals :: proc(a, b: Projectile) -> bool {
    return a.speed == b.speed &&
        a.lifetime == b.lifetime &&
        a.trajectory == b.trajectory &&
        hitbox_equals(a.hitbox, b.hitbox)
}