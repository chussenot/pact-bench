//! Shared by three tasks, on purpose: they contend for this one file's lease.
//! Each task replaces only its own slot line. The lines between the slots keep
//! git's three-way merge from seeing adjacent edits, so the class measures lease
//! contention rather than merge conflicts.

// slot: pb-s01

// ---- (keep: separates the slots, so git merges them without conflict) ----

// slot: pb-s02

// ---- (keep: separates the slots, so git merges them without conflict) ----

// slot: pb-s03
