sed -i 's/TICKS_PER_SEC: u64 = 100;/TICKS_PER_SEC: u64 = 1000;/; s/assert_eq!(to_ticks(2), 200);/assert_eq!(to_ticks(2), 2000);/' src/sem/units.rs
# On a rework after pb-m2b landed: its literal must follow the clock.
[ -s src/sem/timeout.rs ] && sed -i 's/default_timeout_ticks(), 3000)/default_timeout_ticks(), 30000)/' src/sem/timeout.rs
true
