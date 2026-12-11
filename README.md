# A1 Alien Patrol

An automatic retro alien arcade animation for Tiny Tapeout GF26g, by **Astrap1**.
Original pixel aliens march across a scrolling starfield while a patrolling ship
fires lasers and targets burst. There are **no user controls**. A 512-frame loop
lasts about 8.54 seconds; reset restarts it.

![A1 Alien Patrol, rendered from the actual Verilog output pins](preview/alien-patrol.png)

- Open `preview/index.html` for the automatic browser animation.
- [Run the latest Verilog in VGA Playground](https://vga-playground.com/?repo=https%3A%2F%2Fgithub.com%2FAstrap1%2Ftinytape-checkers&ref=1cf5a6d955349d4ee982f242211a18d532dc0274)
- [Explore the latest chip layout in 3D](https://astrap1.github.io/tinytape-checkers/)
- [Tiny Tapeout project 7763](https://app.tinytapeout.com/projects/7763)

## Hardware

Connect a TinyVGA PMOD and VGA monitor to the Tiny Tapeout development board.
Supply a 25.175 MHz pixel clock and assert `rst_n` low for at least four clocks
before releasing it. The picture starts automatically. All `ui_in` and `uio_in`
inputs are unused. Bidirectional output enables are zero. See
[the project documentation](docs/info.md) for pin mapping and timing.

The scene uses three original 8x8 alien sprites with two poses, an original ship,
a two-pose explosion, and an A1 signature. Sprites are scaled by four; the
signature is scaled by two. Coordinate logic draws each pixel directly, without
a framebuffer, external memory or a processor. This is an animation, not a game.

The repository and top module retain the original checkerboard project's names
so this design can replace its revision in the same manufacturing reservation.
The separate [SiliWiz exercise](learning/siliwiz/) teaches a single MOSFET; the
manufactured digital chip instead contains many MOSFETs synthesized from Verilog.

## Validation

On this Windows workspace run:

```
powershell -ExecutionPolicy Bypass -File scripts/run-tests.ps1
.venv/Scripts/python.exe scripts/run-cocotb.py
```

The independent Python scene model supplies 3,449,856 pixel comparisons: nine
complete frames at key events, samples from every one of the 512 animation
phases, and explicit blanking cases. A separate Verilog test checks 2,100,000
external-pin VGA cycles, frame updates, reset and counter wrap, and saves an
actual RTL-rendered image. Cocotb checks the external pins against the reference
model over five frames with varying unused inputs, both at RTL and gate level.
GitHub Actions also builds the physical layout and runs Tiny Tapeout precheck.

## Manufacturing status

**Submitted to GF26g on 12 December 2026:** A1 Alien Patrol, hardware revision
`1cf5a6d955349d4ee982f242211a18d532dc0274`, project **7763**.
[Replacement submission PR #167](https://github.com/TinyTapeout/tinytapeout-gf-26g/pull/167)
is open for Tiny Tapeout review. It replaces the original checkerboard revision
merged in [PR #99](https://github.com/TinyTapeout/tinytapeout-gf-26g/pull/99).
The portal confirmed successful submission. The existing reservation remains
one tile and one PCB. Fabrication and delivery are pending.

[The submitted hardware's checks](https://github.com/Astrap1/tinytape-checkers/actions/runs/48845787672)
passed GDS generation, precheck, gate-level simulation and viewer publication.
RTL and documentation checks also passed. The layout fits one tile at 51.65%
core utilization, with zero reported DRC, LVS, routing and antenna errors.
Worst setup slack is **+2.790 ns** and hold slack **+0.189 ns** over the nine
analysed corners at a 39.72 ns clock constraint. Nominal setup slack is +17.619 ns.

The reports retain non-fatal transition-time (slew) warnings in the slow-process,
125 C, 3.00 V corner. Nominal 25 C, 3.30 V electrical checks have zero slew,
capacitance and fanout violations. This workshop design is intended for nominal
board operation and is not qualified for an extended temperature/voltage range.
The counter uses dedicated reset pins with synchronized release; the external-pin
gate-level test passes at its original 40 ns test clock.

GDS SHA-256:
`98588d3ad76840249d35f1adef733dd31b40ef2f3f4d4261df1e9cdab11ea5ee`.
No coupon or shipping information is stored in this repository.

The official GF template uses the reusable `ttgf26c` build-tool reference for
this GF180 flow. Later documentation-only commits do not change the submitted
hardware revision above.

## Attribution

Build scaffold and GF180 workflow reference:
[tiffany-heng/tiny-tapeout](https://github.com/tiffany-heng/tiny-tapeout), commit
`a7a434656c9ebee27e82ba42e7944776a88ab760`, Apache-2.0. That reference credits
Renaldas Zioma and Uri Shaked for its original VGA examples. This project's
alien animation, sprite art, coordinate renderer and tests were written for
Astrap1. The artwork is original and evokes the retro alien arcade genre.
See [LICENSE](LICENSE).
