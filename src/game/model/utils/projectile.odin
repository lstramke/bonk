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