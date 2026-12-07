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

hitbox_equals :: proc(a,b : Hitbox) -> bool {
    switch av in a {
        case Circle_Hitbox:
            bv, ok := b.(Circle_Hitbox)
            return ok && av.radius == bv.radius

        case Arc_Hitbox:
            bv, ok := b.(Arc_Hitbox)
            if !ok {
                return false
            }

            return av.height == bv.height && 
                av.width == bv.width && 
                av.offset == bv.offset
    }
    return false
}
