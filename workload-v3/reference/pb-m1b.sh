helper=$(grep -o 'pub fn clamp[a-z0-9_]*' src/sem/scale.rs | awk '{print $3}')
cat > src/sem/mix.rs <<RS
//! Linear interpolation.

use super::scale::$helper;

pub fn mix(a: f64, b: f64, t: f64) -> f64 {
    a + (b - a) * $helper(t)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn interpolates_and_clamps() {
        assert_eq!(mix(10.0, 20.0, 0.5), 15.0);
        assert_eq!(mix(10.0, 20.0, 7.0), 20.0);
    }
}
RS
