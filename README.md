# TinyTape Checkers

A Tiny Tapeout digital graphics project: a moving checkerboard with six colour
switches, pause and reverse. Submitted to **Tiny Tapeout GF 26g** on
11 December 2026, using the GF180 process.

- [Run the submitted Verilog in VGA Playground](https://vga-playground.com/?repo=https%3A%2F%2Fgithub.com%2FAstrap1%2Ftinytape-checkers&ref=5e02838ae1e58f9551023554ae44dd4fbf658a27)
- [Explore the chip layout in 3D](https://astrap1.github.io/tinytape-checkers/)
- [Manufacturing submission PR #99](https://github.com/TinyTapeout/tinytapeout-gf-26g/pull/99)
- [Tiny Tapeout project page](https://app.tinytapeout.com/projects/7763)

- `src/`: synthesizable Verilog and VGA timing.
- `info.yaml`: submission metadata and pin mapping. Public author: `Astrap1`.
- `docs/info.md`: hardware instructions and design documentation.
- `learning/siliwiz/`: a separate, verified beginner MOSFET drawing and walkthrough.
- `test/checkers_tb.v`: independent, exhaustive pin-level RTL test.
- `test/test.py`: cocotb test used for RTL and gate-level CI.

## Controls

| Inputs | Action |
| --- | --- |
| 0 and 1 | Blue channel, inverted two-bit value |
| 2 and 3 | Green channel, inverted two-bit value |
| 4 and 5 | Red channel, inverted two-bit value |
| 6 | High pauses animation |
| 7 | High reverses animation |

All inputs low produce an animated white/grey checkerboard. Colour changes are
applied once per frame. Hardware needs a TinyVGA PMOD, VGA monitor, and 25.175 MHz
pixel clock. See `docs/info.md` for reset and output connections.

## Validation

Run `powershell -File scripts/run-tests.ps1` on this
workspace, or compile `test/checkers_tb.v` with Icarus Verilog on another machine.
The test checks ten complete VGA frames through external pins and writes an
actual RTL-rendered image to `build/checkerboard.ppm`.

## Manufacturing status

The portal confirmed successful submission of hardware revision
`5e02838ae1e58f9551023554ae44dd4fbf658a27` to **GF 26g**, project **7763**.
The workshop coupon reserved one tile and one PCB; the displayed submission
total was **EUR 0**. No coupon value or shipping details are stored here.

[The submitted revision's checks](https://github.com/Astrap1/tinytape-checkers/actions/runs/48706661742)
passed GDS generation, precheck, gate-level simulation and viewer publication.
RTL simulation and documentation also passed. The final layout fits one tile,
has zero reported DRC, LVS, routing and antenna errors, and has positive setup
and hold slack at the 25.175 MHz pixel clock.

The shuttle repository's independent submission validation and precheck also
passed. PR #99 is open, awaiting Tiny Tapeout's integration review. This is a
submitted design, not a claim that physical fabrication or delivery is complete.
Shipping arrangements remain to be confirmed through the workshop/program.

The official GF template currently uses the `ttgf26c` build-tool reference for
this GF180 flow; that reference is preserved even though the selected shuttle
is GF 26g. Later README-only updates do not change the submitted hardware
revision identified above.

## Attribution

Reference: https://github.com/tiffany-heng/tiny-tapeout at commit
`a7a434656c9ebee27e82ba42e7944776a88ab760` (Apache-2.0). Its template structure and
GF180 workflow configuration are retained. The project RTL and tests were
written for this design. The source reference credits Renaldas Zioma and Uri
Shaked for the original VGA examples. See `LICENSE`.
