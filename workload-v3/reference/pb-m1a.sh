sed -i 's/clamp01/clamp_unit/g' src/sem/scale.rs
# On a rework after pb-m1b landed: its caller must follow the rename.
[ -s src/sem/mix.rs ] && sed -i 's/clamp01/clamp_unit/g' src/sem/mix.rs
true
