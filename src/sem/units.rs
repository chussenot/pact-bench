//! Time units.

/// Clock ticks in one second.
pub const TICKS_PER_SEC: u64 = 100;

/// `secs` seconds, in ticks.
pub fn to_ticks(secs: u64) -> u64 {
    secs * TICKS_PER_SEC
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn converts_seconds_to_ticks() {
        assert_eq!(to_ticks(2), 200);
    }
}
