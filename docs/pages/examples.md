# Worked examples

Each example below is a task from daily work. The Rust and Python code do the same job and print the same result.

## Outline of a wing section at one point

A wing section has a chord of 0.5 m. The section is a NACA 2412: 2 percent camber at 40 percent chord, and 12 percent thickness. We want the upper and lower surface points at 30 percent chord.

```rust
use ricemath_aero_basic::{Error, TrailingEdge, naca4_surface};

fn main() -> Result<(), Error> {
    // Chord fractions: camber 0.02, camber position 0.4, thickness 0.12, sample at x = 0.3.
    let [xu, yu, xl, yl] = naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Closed)?;
    let chord = 0.5_f64; // metres
    println!("upper {:.4} {:.4} m", xu * chord, yu * chord);
    println!("lower {:.4} {:.4} m", xl * chord, yl * chord);
    Ok(())
}
```

```python
from pyrmathaerobasic import TrailingEdge, naca4_surface

s = naca4_surface(0.02, 0.4, 0.12, 0.3, TrailingEdge.CLOSED)  # chord fractions
chord = 0.5  # metres
print(f"upper {s.xu * chord:.4f} {s.yu * chord:.4f} m")
print(f"lower {s.xl * chord:.4f} {s.yl * chord:.4f} m")
```

Printed result:

```text
upper 0.1493 0.0394 m
lower 0.1507 -0.0206 m
```

The upper point sits above the lower point, so the section has a curved top. Use these points to draw the outline in metres.

## Lift of a cambered section at 4 degrees

A NACA 2412 section is at an angle of attack of 4 degrees. The thin-airfoil method gives its lift and its moments. The angle is 0.0698 radian.

```rust
use ricemath_aero_basic::{Error, thin_naca4};

fn main() -> Result<(), Error> {
    let alpha = 4.0_f64.to_radians(); // radians
    let [alpha_l0, cl, _cm_le, cm_c4] = thin_naca4(0.02_f64, 0.4, alpha)?;
    println!("alpha_l0 {:.4} rad", alpha_l0);
    println!("cl {:.4}", cl);
    println!("cm_c4 {:.4}", cm_c4);
    Ok(())
}
```

```python
import math

from pyrmathaerobasic import thin_naca4

t = thin_naca4(0.02, 0.4, math.radians(4.0))  # radians
print(f"alpha_l0 {t.alpha_l0:.4f} rad")
print(f"cl {t.cl:.4f}")
print(f"cm_c4 {t.cm_c4:.4f}")
```

Printed result:

```text
alpha_l0 -0.0363 rad
cl 0.6664
cm_c4 -0.0531
```

The lift coefficient is positive, so the section makes lift at this angle. The moment is negative, so it turns the nose down.

## Lift and induced drag of a wing with aspect ratio 8

A straight wing has an aspect ratio of 8. The section lift slope is 2 pi per radian, and the wing is at 4 degrees. The elliptic lifting-line method gives the lift coefficient and the induced drag coefficient.

```rust
use core::f64::consts::PI;
use ricemath_aero_basic::{Error, elliptic_wing};

fn main() -> Result<(), Error> {
    let [cl, cdi] = elliptic_wing(8.0_f64, 2.0 * PI, 4.0_f64.to_radians())?;
    println!("cl {:.4}", cl);
    println!("cdi {:.5}", cdi);
    Ok(())
}
```

```python
import math

from pyrmathaerobasic import elliptic_wing

w = elliptic_wing(8.0, 2.0 * math.pi, math.radians(4.0))  # dimensionless
print(f"cl {w.cl:.4f}")
print(f"cdi {w.cdi:.5f}")
```

Printed result:

```text
cl 0.3509
cdi 0.00490
```

The induced drag is small but not zero. It comes from the lift, so a higher aspect ratio lowers it.
