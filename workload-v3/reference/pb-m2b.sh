ticks=$(( 30 * $(grep -o 'TICKS_PER_SEC: u64 = [0-9]*' src/sem/units.rs | grep -o '[0-9]*$') ))
cat > src/sem/timeout.rs <<RS
//! Default timeouts.

use super::units::to_ticks;

pub fn default_timeout_ticks() -> u64 {
    to_ticks(30)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_is_thirty_seconds() {
        assert_eq!(default_timeout_ticks(), $ticks);
    }
}
RS
