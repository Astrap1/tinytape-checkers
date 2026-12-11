# A1 Alien Patrol

## How it works

A1 Alien Patrol is an automatic retro alien arcade animation with original
pixel art. Three rows of seven aliens march sideways over a moving starfield.
A ship follows a repeating patrol and fires at one alien at a time. Each shot
ends with an explosion and a brief gap before the alien returns in the next
shot cycle. An A1 signature identifies the design. No user controls are needed.

The 512-frame animation lasts about 8.54 seconds. Alien poses alternate every
16 frames. The formation moves one pixel every four frames, with small vertical
steps. A laser/explosion cycle lasts 64 frames; the ship moves towards its next
target during the last 16 frames. The display resets to the start after frame
511. This is a fixed repeating animation, with no game state or player input.

A pixel clock drives 800 positions per line and 525 lines per frame. The visible
area is 640x480. Horizontal sync is active low at x=656..751; vertical sync is
active low at y=490..491. RGB is black throughout blanking. A 25.175 MHz clock
gives approximately 59.94 frames per second. RGB uses two bits per channel.

The circuit uses VGA position counters, a nine-bit animation counter, small
constant sprite patterns and combinational coordinate logic. There is no
framebuffer. Animation state changes only at the end of a complete VGA frame.
All sequential logic uses the pixel clock. Unused inputs have no effect, and
all bidirectional outputs and output enables are tied low. No audio is used.
The renderer uses two stages: frame geometry, then pixel coordinates and sprite
lookup. Colour and both sync signals have a matching two-clock latency. Each
stage has a full clock period, and colour stays aligned with sync.
The animation counter has a dedicated asynchronous reset with a two-register
synchronous release so its gate-level startup state is deterministic.

The historical top name `tt_um_astrap1_tinytape_checkers` is kept so this
animation can be submitted as a revision of the existing project.

## How to test

1. Connect a TinyVGA PMOD to the dedicated output pins and attach a VGA monitor.
2. Select this project on the Tiny Tapeout development board.
3. Supply a 25.175 MHz clock and hold rst_n low for at least four clock cycles.
4. Release reset. Pink, cyan and green alien rows should march across the screen.
5. Watch the ship automatically fire, show an explosion, and move to its next target.
6. Allow about nine seconds to see the complete loop. Reset restarts the animation.

All user input switches are unused. Output mapping: uo[0]=R1, uo[1]=G1,
uo[2]=B1, uo[3]=VSync, uo[4]=R0, uo[5]=G0, uo[6]=B0, uo[7]=HSync.
R1/G1/B1 are the more significant colour bits.

Verification compares millions of scene pixels against an independent Python
reference, covers all 512 phases, checks five complete frames of VGA timing,
and checks reset and animation counter wrap. A cocotb external-pin scoreboard
also runs against the final gate-level netlist. GDS generation, precheck and
timing checks must pass before the replacement revision is submitted.

## External hardware

- TinyVGA PMOD
- VGA monitor
- Tiny Tapeout development board with 25.175 MHz clock support

## Credits

Build scaffold and GF180 workflow reference:
https://github.com/tiffany-heng/tiny-tapeout (Apache-2.0).
The animation, sprites, coordinate renderer and tests were written for this
project. The graphics evoke the retro alien arcade genre with original art.
