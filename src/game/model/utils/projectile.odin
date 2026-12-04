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

trajectory_from_string :: proc(name: string) -> (Trajectory, bool) {
    switch name {
    case "straight":
        return .STRAIGHT, true
    case "ballistic":
        return .BALLISTIC, true
    }

    return {}, false
}
