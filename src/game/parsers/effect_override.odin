package parsers

import "base:runtime"
import "core:log"
import "core:strings"
import "../../data_loading"
import "../model/effects"
import "../registry"

@(private)
parse_effect_references :: proc(
    effect_values: []data_loading.DocumentValue,
    effect_registry: ^registry.Effect_Registry,
    allocator: runtime.Allocator,
) -> ([]effects.Effect, Parse_Error) {
    if effect_registry == nil {
        return nil, invalid_format("effect registry is required to resolve effects")
    }

    parsed_effects := make([]effects.Effect, len(effect_values), allocator)
    for effect_value, index in effect_values {
        effect_mapping, is_mapping := effect_value.(map[string]data_loading.DocumentValue)
        if !is_mapping {
            return nil, invalid_format("effect entries must be mappings")
        }

        id, id_is_string := required_string(effect_mapping, "id")
        if !id_is_string {
            return nil, invalid_format("effect entry field 'id' is missing or must be a string")
        }

        effect, effect_exists := registry.get_effect(effect_registry, id)
        if !effect_exists {
            return nil, invalid_format(strings.concatenate({"effect '", id, "' is not registered"}, allocator))
        }

        if _, has_overrides := effect_mapping["overrides"]; has_overrides {
            overrides, is_overrides_mapping := required_mapping(effect_mapping, "overrides")
            if !is_overrides_mapping {
                return nil, invalid_format("effect 'overrides' must be a mapping")
            }

            apply_effect_overrides(&effect, overrides)
        }

        parsed_effects[index] = effect
    }

    return parsed_effects, {}
}

@(private="file")
apply_effect_overrides :: proc(
    effect: ^effects.Effect,
    overrides: map[string]data_loading.DocumentValue,
) {
    switch &value in effect {
    case effects.Instant_Heal:
        for key, _ in overrides {
            switch key {
            case "amount":
                amount, ok := required_f64(overrides, "amount")
                if !ok {
                    log.warnf(
                        "Effect '%s' override 'amount' must be a floating-point number; keeping default",
                        value.id,
                    )
                } else {
                    value.amount = amount
                }
            case:
                log.warnf("Effect '%s' does not support override '%s'; ignoring", value.id, key)
            }
        }

    case effects.Heal_Over_Time:
        for key, _ in overrides {
            switch key {
            case "amount_per_tick":
                amount_per_tick, ok := required_f64(overrides, "amount_per_tick")
                if !ok {
                    log.warnf(
                        "Effect '%s' override 'amount_per_tick' must be a floating-point number; keeping default",
                        value.id,
                    )
                } else {
                    value.amount_per_tick = amount_per_tick
                }
            case "duration":
                duration, ok := required_f64(overrides, "duration")
                if !ok {
                    log.warnf(
                        "Effect '%s' override 'duration' must be a floating-point number; keeping default",
                        value.id,
                    )
                } else {
                    value.duration = duration
                }
            case:
                log.warnf("Effect '%s' does not support override '%s'; ignoring", value.id, key)
            }
        }

    case effects.Speed_Modifier:
        for key, _ in overrides {
            switch key {
            case "multiplier":
                multiplier, ok := required_f64(overrides, "multiplier")
                if !ok {
                    log.warnf(
                        "Effect '%s' override 'multiplier' must be a floating-point number; keeping default",
                        value.id,
                    )
                } else {
                    value.multiplier = multiplier
                }
            case "duration":
                duration, ok := required_f64(overrides, "duration")
                if !ok {
                    log.warnf(
                        "Effect '%s' override 'duration' must be a floating-point number; keeping default",
                        value.id,
                    )
                } else {
                    value.duration = duration
                }
            case:
                log.warnf("Effect '%s' does not support override '%s'; ignoring", value.id, key)
            }
        }
    }
}
