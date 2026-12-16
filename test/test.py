import os
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


async def spi_send_word(dut, word):
    """Send 32-bit word MSB-first over SPI (ui_in[0]=sck, ui_in[1]=mosi, ui_in[2]=ss_n)."""
    for i in range(31, -1, -1):
        bit = (word >> i) & 1
        # Keep ss_n=0, sck=0, set mosi
        dut.ui_in.value = (bit << 1)
        await ClockCycles(dut.clk, 8)
        # Rising edge of sck
        dut.ui_in.value = (bit << 1) | 0x01
        await ClockCycles(dut.clk, 8)
        # Falling edge of sck
        dut.ui_in.value = (bit << 1)
    await ClockCycles(dut.clk, 16)


@cocotb.test()
async def test_efpga_not_gate(dut):
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # 1. Reset (ss_n = 1 idle)
    dut.ena.value = 1
    dut.uio_in.value = 0
    dut.ui_in.value = 0b0000_0100
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 10)

    # Check fixed uio_oe = 8'b0110_0000
    assert int(dut.uio_oe.value) == 0b0110_0000

    # 2. Start SPI session (ss_n = 0)
    dut.ui_in.value = 0b0000_0000
    await ClockCycles(dut.clk, 10)

    # Sync Header
    await spi_send_word(dut, 0xFAB0_FAB1)

    # Clear all 20 frames of Column X1
    await spi_send_word(dut, 0x080F_FFFF)
    await spi_send_word(dut, 0x0000_0000)  # Row 2 (Y2)
    await spi_send_word(dut, 0x0000_0000)  # Row 1 (Y1)

    # Write Frame 18 of Column X1 (Tile_X1Y1 ConfigBits[18:6])
    await spi_send_word(dut, 0x0804_0000)
    await spi_send_word(dut, 0x0000_0000)  # Row 2 (Y2)
    await spi_send_word(dut, 0x0000_0155)  # Row 1 (Y1)

    # Write Frame 19 of Column X1 (Tile_X1Y1 ConfigBits[5:0])
    await spi_send_word(dut, 0x0808_0000)
    await spi_send_word(dut, 0x0000_0000)  # Row 2 (Y2)
    await spi_send_word(dut, 0x5400_0000)  # Row 1 (Y1)

    # Desync (bit 20 = 1) and pull ss_n HIGH
    await spi_send_word(dut, 0x0010_0000)
    await ClockCycles(dut.clk, 10)
    dut.ui_in.value = 0b0000_0100
    await ClockCycles(dut.clk, 10)

    # 3. Verify NOT gate on Tile_X1Y1 (RTL only)
    if os.environ.get("GATES") != "yes":
        tile = dut.user_project.eFPGA_top_inst.eFPGA_inst.Tile_X1Y1_LUT4x8_ha
        tile.LA_I1.value = 0
        tile.LA_I2.value = 0
        tile.LA_I3.value = 0

        tile.LA_I0.value = 0
        await Timer(20, unit="ns")
        assert int(tile.LA_O.value) == 1, f"Expected LA_O=1, got {tile.LA_O.value}"

        tile.LA_I0.value = 1
        await Timer(20, unit="ns")
        assert int(tile.LA_O.value) == 0, f"Expected LA_O=0, got {tile.LA_O.value}"
        dut._log.info("PASS: Tile_X1Y1 NOT gate verified!")
