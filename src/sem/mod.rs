//! Two pairs of tasks that merge cleanly and break each other, on purpose:
//! one changes something in its own file that the other's new code relies on.

pub mod mix;
pub mod scale;
pub mod timeout;
pub mod units;
