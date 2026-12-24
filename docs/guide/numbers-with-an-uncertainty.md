```rust
use ricemath_aero_basic::naca4::naca4_thickness_u;
use ricemath_aero_basic::uncertain::Measured;
use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
let plain = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
let t = Measured::new(0.12_f64, 0.01).unwrap();
let x = Measured::new(0.3, 0.0).unwrap();
let r = naca4_thickness_u(t, x, TrailingEdge::Open).unwrap();
println!("plain: {plain}");
println!("uncertain: {r}");
println!("same bits: {}", r.value.to_bits() == plain.to_bits());
```
```text
x
```
