# Reference solution, adapting to the tree it finds: used by ref-worker.sh and check.py.
cat > src/reg/square.rs <<'RS'
//! The `square` operation.

pub fn square(x: i64) -> i64 {
    x * x
}

#[cfg(test)]
mod tests {
    #[test]
    fn is_registered_and_correct() {
        assert_eq!(crate::reg::op("square").map(|f| f(7)), Some(49));
    }
}
RS
grep -q '"square"' src/reg/mod.rs || sed -i 's|^    \]$|        ("square", square::square),\n    ]|' src/reg/mod.rs
