package weapons

Attack :: struct {
    mode: Attack_Mode,
    cooldown: f64,
    use_time: f64
}


Attack_Mode :: enum {
    SINGLE,
    SWING
}