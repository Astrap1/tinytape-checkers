# A1 Alien Patrol

An automatic retro alien arcade animation for Tiny Tapeout GF26g, by **Astrap1**.
Original pixel aliens march across a scrolling starfield while a patrolling ship
fires lasers and targets burst. There are **no user controls**. A 512-frame loop
lasts about 8.54 seconds; reset restarts it.

![A1 Alien Patrol, rendered from the actual Verilog output pins](preview/alien-patrol.png)

- Open `preview/index.html` for the automatic browser animation.
- [Run the latest Verilog in VGA Playground](https://vga-playground.com/?repo=https%3A%2F%2Fgithub.com%2FAstrap1%2Ftinytape-checkers&ref=main)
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

The original checkerboard revision `5e02838ae1e58f9551023554ae44dd4fbf658a27`
was submitted to GF26g and [merged in shuttle PR #99](https://github.com/TinyTapeout/tinytapeout-gf-26g/pull/99).
This alien animation is its replacement revision, undergoing verification.
The existing reservation is one tile and one PCB. Fabrication and delivery are
not yet complete. No coupon or shipping information is stored in this repository.

The official GF template uses the reusable `ttgf26c` build-tool reference for
this GF180 flow; it is retained for GF26g. Timing is constrained to 39.72 ns.

## Attribution

Build scaffold and GF180 workflow reference:
[tiffany-heng/tiny-tapeout](https://github.com/tiffany-heng/tiny-tapeout), commit
`a7a434656c9ebee27e82ba42e7944776a88ab760`, Apache-2.0. That reference credits
Renaldas Zioma and Uri Shaked for its original VGA examples. This project's
alien animation, sprite art, coordinate renderer and tests were written for
Astrap1. The artwork is original and evokes the retro alien arcade genre.
See [LICENSE](LICENSE).
