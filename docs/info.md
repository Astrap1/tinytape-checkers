# TinyTape Checkers

## How it works

TinyTape Checkers generates a 640x480 VGA checkerboard with 64-pixel squares.
The picture moves two pixels horizontally and one pixel vertically per frame.
It uses counters and combinational logic rather than a framebuffer.
All sequential logic uses the pixel clock; animation updates at the end of a frame.

The first six inputs select an inverted six-bit RGB colour. Bits 5:4 control red,
3:2 green, and 1:0 blue. Each channel has four levels. The other square colour
is obtained by XORing the colour with binary 101010, so a pattern is visible for
every colour selection, including all inputs low. Inputs pass through two
synchronizer registers. The palette is sampled at a frame boundary; simultaneous
changes to multiple physical switches are not guaranteed to be atomic.

Input 6 high pauses movement. Input 7 high reverses movement. These controls take
effect at frame boundaries after synchronization. The picture can be recoloured
while paused. All bidirectional outputs and output enables are tied low.

Timing uses 800 pixel clocks per line and 525 lines per frame, including blanking.
Horizontal sync is active low over positions 656 through 751. Vertical sync is
active low on lines 490 and 491. RGB is black outside the 640x480 visible region.
A 25.175 MHz clock gives approximately 59.94 frames per second. No audio is used.

## How to test

1. Connect a TinyVGA PMOD to the dedicated output pins and attach a VGA monitor.
2. Select this project on the Tiny Tapeout board and supply a 25.175 MHz clock.
3. Set all user inputs low and hold rst_n low for at least four clock cycles.
4. Release reset. A moving white/grey checkerboard should appear.
5. Change inputs 0 through 5 to recolour it. Each pair controls one colour channel.
6. Set input 6 high to freeze movement, then low to resume.
7. Set input 7 high to reverse movement.

The output mapping is uo[0]=R1, uo[1]=G1, uo[2]=B1, uo[3]=VSync,
uo[4]=R0, uo[5]=G0, uo[6]=B0, uo[7]=HSync. R1/G1/B1 are the more significant bits.
The six colour controls are inverted: 00 selects full intensity for that channel.

RTL validation includes an independent, output-pin scoreboard that checks every
pixel in ten full frames, sync pulse lengths, blanking, colour changes, pause,
reverse, animation wraparound, and reset during a frame. A separate cocotb test
samples pin-level behaviour and also runs against the gate-level netlist in CI.
GDS, precheck, timing, LVS and gate-level validation must pass before submission.

## External hardware

- TinyVGA PMOD
- VGA monitor
- Tiny Tapeout development board with suitable clock support

## Credits

Inspired by the Tiny Tapeout VGA Playground Checkers preset and the workshop
reference at https://github.com/tiffany-heng/tiny-tapeout. The project structure
and ttgf26c workflow configuration originate from that Apache-2.0 repository.
The graphics RTL and timing generator in this project are new implementations.
