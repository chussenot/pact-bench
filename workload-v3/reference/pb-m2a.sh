sed -i 's/TICKS_PER_SEC: u64 = 100;/TICKS_PER_SEC: u64 = 1000;/; s/assert_eq!(to_ticks(2), 200);/assert_eq!(to_ticks(2), 2000);/' src/sem/units.rs
