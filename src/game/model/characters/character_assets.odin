package characters

import "../utils"

Character_Assets :: struct {
    frame_size:   [2]i64,
    scale:        f64,
    pivot:        [2]i64,
    icon:         Maybe(string),
    portrait:     Maybe(string),
    assets:   utils.Assets,
}

character_assets_equals :: proc(a, b: Character_Assets) -> bool {
    if !utils.assets_equals(a.assets, b.assets) ||
        a.frame_size != b.frame_size ||
        a.scale != b.scale ||
        a.pivot != b.pivot ||
        !optional_string_equals(a.icon, b.icon) ||
        !optional_string_equals(a.portrait, b.portrait) {
        return false
    }

    return true
}

@(private="file")
optional_string_equals :: proc(a, b: Maybe(string)) -> bool {
    a_value, a_is_some := a.?
    b_value, b_is_some := b.?
    if a_is_some != b_is_some {
        return false
    }
    return !a_is_some || a_value == b_value
}
