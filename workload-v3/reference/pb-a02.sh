# Reference solution, adapting to the tree it finds: used by ref-worker.sh and check.py.
cat > src/reg/halve.rs <<'RS'
//! The `halve` operation.

pub fn halve(x: i64) -> i64 {
    x / 2
}

#[cfg(test)]
mod tests {
    #[test]
    fn is_registered_and_correct() {
        assert_eq!(crate::reg::op("halve").map(|f| f(9)), Some(4));
    }
}
RS
grep -q '"halve"' src/reg/mod.rs || sed -i 's|^    \]$|        ("halve", halve::halve),\n    ]|' src/reg/mod.rs
