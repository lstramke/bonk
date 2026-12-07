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

projectile_equals :: proc(a, b: Projectile) -> bool {
    if a.speed != b.speed {
        return false
    }

    if a.lifetime != b.lifetime {
        return false
    }

    if a.trajectory != b.trajectory {
        return false
    }

    if !hitbox_equals(a.hitbox, b.hitbox) {
        return false
    }

    return true
}
