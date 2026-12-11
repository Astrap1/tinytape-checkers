"""Pin-level tests shared by RTL and the shuttle's gate-level simulation."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


@cocotb.test()
async def test_project(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    # 40 ns is also safe for timing checks; hardware uses 25.175 MHz.
    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())

    async def advance(cycles):
        await ClockCycles(dut.clk, cycles, rising=False)
        await Timer(1, unit="ns")

    await advance(6)
    dut.rst_n.value = 1

    async def frame(palette, phase):
        # Start at (0,0) on a falling edge. Check boundary pixels on every line.
        for y in range(525):
            previous_x = 0
            for x in (0, 63, 64, 639, 640, 655, 656, 751, 752, 799):
                if x != previous_x:
                    await advance(x - previous_x)
                value = int(dut.uo_out.value)
                assert (value >> 7) & 1 == int(not 656 <= x < 752), (x, y, "hsync")
                assert (value >> 3) & 1 == int(not 490 <= y < 492), (x, y, "vsync")
                expected = 0
                if x < 640 and y < 480:
                    expected = (~palette) & 63
                    square = (((x + phase * 2) // 64) ^ ((y + phase) // 64)) & 1
                    if not square:
                        expected ^= 0b101010
                rgb = (((value & 1) << 5) | (((value >> 4) & 1) << 4)
                       | (((value >> 1) & 1) << 3) | (((value >> 5) & 1) << 2)
                       | (((value >> 2) & 1) << 1) | ((value >> 6) & 1))
                assert rgb == expected, (x, y, rgb, expected)
                assert int(dut.uio_out.value) == 0
                assert int(dut.uio_oe.value) == 0
                previous_x = x
            await advance(1)

    await frame(0, 0)
    await frame(0, 1)
    dut.ui_in.value = 0x55  # new palette, pause
    await frame(0, 2)
    await frame(0x15, 2)
    await frame(0x15, 2)
    dut.ui_in.value = 0x95  # same palette, reverse, unpause
    await frame(0x15, 2)
    await frame(0x15, 1)
