"""External-pin scoreboard shared by RTL and manufactured gate-level netlist."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer
from arcade_model import pixel

@cocotb.test()
async def test_project(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    # Functional gate simulation assigns an artificial 1 ns to every gate.
    # Allow that model to settle; real 25.175 MHz timing is checked separately
    # with extracted parasitics and the GF180 timing libraries in the GDS flow.
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())

    async def advance(cycles):
        await ClockCycles(dut.clk, cycles, rising=False)
        await Timer(1, unit="ns")

    await advance(6)
    dut.rst_n.value = 1
    await advance(2)  # Matched two-clock pipeline for RGB and both sync signals.
    for frame in range(5):
        # Vary every unused input; the automatic animation must continue unchanged.
        dut.ui_in.value = (0, 255, 85, 170, 195)[frame]
        dut.uio_in.value = 255-frame*37
        for y in range(525):
            previous_x = 0
            for x in (0, 64, 76, 128, 144, 160, 256, 639, 640, 656, 752, 799):
                if x != previous_x:
                    await advance(x-previous_x)
                value = int(dut.uo_out.value)
                assert (value >> 7) & 1 == int(not 656 <= x < 752), (x,y,"hsync")
                assert (value >> 3) & 1 == int(not 490 <= y < 492), (x,y,"vsync")
                rgb = (((value & 1)<<5) | (((value>>4)&1)<<4)
                       | (((value>>1)&1)<<3) | (((value>>5)&1)<<2)
                       | (((value>>2)&1)<<1) | ((value>>6)&1))
                assert rgb == pixel(x,y,frame), (x,y,frame,rgb,pixel(x,y,frame))
                assert int(dut.uio_out.value) == 0
                assert int(dut.uio_oe.value) == 0
                previous_x = x
            await advance(1)
    # Mid-frame reset must restart at frame zero, including through gate-level pins.
    await advance(12345)
    dut.rst_n.value = 0
    await advance(4)
    dut.rst_n.value = 1
    assert int(dut.uo_out.value) == 0x88  # black at (0,0), both syncs high
