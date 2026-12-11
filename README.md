# TinyTape Checkers

A Tiny Tapeout digital graphics project: a moving checkerboard with six colour
switches, pause and reverse. The target configuration is the same `ttgf26c`
GF180 configuration found in Tiffany Heng's workshop reference.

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

This design is being prepared at https://github.com/Astrap1/tinytape-checkers.
It has not been submitted for manufacture.
The preserved template targets `ttgf26c`; availability and coupon eligibility
must be confirmed in the submission portal before using that run. Passing RTL
tests alone does not prove tile fit or manufacturability. The GDS, precheck,
timing, LVS, documentation and gate-level jobs still need to run successfully
in the project repository. The user approved publication with author name
Astrap1. No coupon is stored in this repository.

## Attribution

Reference: https://github.com/tiffany-heng/tiny-tapeout at commit
`a7a434656c9ebee27e82ba42e7944776a88ab760` (Apache-2.0). Its template structure and
GF180 workflow configuration are retained. The project RTL and tests were
written for this design. The source reference credits Renaldas Zioma and Uri
Shaked for the original VGA examples. See `LICENSE`.
