# Reference solution, adapting to the tree it finds: used by ref-worker.sh and check.py.
cat > src/reg/negate.rs <<'RS'
//! The `negate` operation.

pub fn negate(x: i64) -> i64 {
    -x
}

#[cfg(test)]
mod tests {
    #[test]
    fn is_registered_and_correct() {
        assert_eq!(crate::reg::op("negate").map(|f| f(5)), Some(-5));
    }
}
RS
grep -q '"negate"' src/reg/mod.rs || sed -i 's|^    \]$|        ("negate", negate::negate),\n    ]|' src/reg/mod.rs
