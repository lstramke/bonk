package utils

Explosion :: struct {
    trigger: Explosion_Trigger,
    timer: f64,
    mode: Explosion_Mode,
    hitbox: Hitbox,
    effect: Explosion_Effect,
    affects_owner: bool,
}

Explosion_Trigger :: enum {
    TIMER,
}

Explosion_Mode :: enum {
    INSTANT,
}

Explosion_Effect :: enum {
    DAMAGE,
}

explosion_equals :: proc(a, b: Explosion) -> bool {
    return a.trigger == b.trigger &&
        a.timer == b.timer &&
        a.mode == b.mode &&
        hitbox_equals(a.hitbox, b.hitbox) &&
        a.effect == b.effect &&
        a.affects_owner == b.affects_owner
}