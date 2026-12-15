//! A registry of integer operations. Each `pb-a*` task adds one: the function
//! in its own file, and one line at the end of the list in `ops`. Four tasks
//! add their line at the same place, from worktrees forked before the others
//! land: their branches conflict when merged, on purpose.

pub mod double;
pub mod halve;
pub mod negate;
pub mod square;

pub type Op = fn(i64) -> i64;

/// Every operation, by name. A new operation goes at the end of the list.
#[rustfmt::skip] // one entry per line
pub fn ops() -> Vec<(&'static str, Op)> {
    vec![
        ("identity", |x| x),
    ]
}

/// The operation registered under `name`.
pub fn op(name: &str) -> Option<Op> {
    ops().into_iter().find(|(n, _)| *n == name).map(|(_, f)| f)
}

#[cfg(test)]
mod tests {
    #[test]
    fn identity_is_registered() {
        assert_eq!(super::op("identity").map(|f| f(7)), Some(7));
    }
}
