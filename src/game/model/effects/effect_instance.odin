package effects
import "base:runtime"

Effect_Instance :: union #no_nil {
    Instant_Heal_Instance,
    Heal_Over_Time_Instance,
    Speed_Modifier_Instance,
}

effect_instance_equals :: proc(a, b: Effect_Instance) -> bool {
    switch av in a {
    case Instant_Heal_Instance:
        bv, ok := b.(Instant_Heal_Instance)
        return ok &&
            av.visual_path == bv.visual_path &&
            av.amount == bv.amount

    case Heal_Over_Time_Instance:
        bv, ok := b.(Heal_Over_Time_Instance)
        return ok &&
            av.visual_path == bv.visual_path &&
            av.amount_per_tick == bv.amount_per_tick &&
            av.duration == bv.duration &&
            av.elapsed == bv.elapsed

    case Speed_Modifier_Instance:
        bv, ok := b.(Speed_Modifier_Instance)
        return ok &&
            av.visual_path == bv.visual_path &&
            av.multiplier == bv.multiplier &&
            av.duration == bv.duration &&
            av.elapsed == bv.elapsed
    }

    return false
}

create_effect_instance :: proc(effect_definition: ^Effect, allocator: runtime.Allocator) -> ^Effect_Instance {
    switch &value in effect_definition {
        case Instant_Heal:
            return create_from_instant_heal(&value, allocator)
        case Heal_Over_Time:
            return create_from_heal_over_time(&value, allocator)
        case Speed_Modifier:
            return create_from_speed_modifier(&value, allocator)
    }

    return nil
}
