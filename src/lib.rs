//! pact-bench: a fixed workload for pact scheduling experiments.
//!
//! Every module a task writes is declared here and exists as an empty file at
//! the base commit, so a task touches only the files its manifest entry lists.

pub mod expr;
pub mod ind;
pub mod reg;
pub mod sem;
pub mod text;
