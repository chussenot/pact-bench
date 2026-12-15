# Reference solution, adapting to the tree it finds: used by ref-worker.sh and check.py.
cat > src/reg/double.rs <<'RS'
//! The `double` operation.

pub fn double(x: i64) -> i64 {
    x * 2
}

#[cfg(test)]
mod tests {
    #[test]
    fn is_registered_and_correct() {
        assert_eq!(crate::reg::op("double").map(|f| f(21)), Some(42));
    }
}
RS
grep -q '"double"' src/reg/mod.rs || sed -i 's|^    \]$|        ("double", double::double),\n    ]|' src/reg/mod.rs
