package utils

Audio :: struct {
    clips: map[string]string,
}

audio_equals :: proc(a, b: Audio) -> bool {
    if len(a.clips) != len(b.clips) {
        return false
    }
    for name, path in a.clips {
        other_path, exists := b.clips[name]
        if !exists || path != other_path {
            return false
        }
    }
    return true
}