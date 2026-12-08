package utils

Visual :: union {
    Sprite,
    Spritesheet,
}

Sprite :: struct {
    path: string,
}

Spritesheet :: struct {
    path: string,
    animations: map[string]Animation,
}

visual_equals :: proc(a, b: Visual) -> bool {
    switch av in a {
    case Sprite:
        bv, ok := b.(Sprite)
        return ok && av.path == bv.path
    case Spritesheet:
        bv, ok := b.(Spritesheet)
        if !ok || av.path != bv.path || len(av.animations) != len(bv.animations) {
            return false
        }
        for name, animation in av.animations {
            other_animation, exists := bv.animations[name]
            if !exists || !animation_equals(animation, other_animation) {
                return false
            }
        }
        return true
    }
    return false
}