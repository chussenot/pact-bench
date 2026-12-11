//! A tiny arithmetic language, built as a dependency chain: each module uses
//! the one before it.

pub mod eval;
pub mod parse;
pub mod run;
pub mod show;
pub mod token;
