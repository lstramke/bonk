package effects

Effect_Instance :: union #no_nil {
    Instant_Heal_Instance,
    Heal_Over_Time_Instance,
    Speed_Modifier_Instance,
}

create_effect_instance :: proc {
    create_from_instant_heal,
    create_from_heal_over_time,
    create_from_speed_modifier,
}
