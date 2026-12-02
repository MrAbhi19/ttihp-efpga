`default_nettype none

// SPI-only configuration front end.
// SPI words (32 bit, MSB first) go straight into ConfigFSM.
module eFPGA_Config #(
    parameter integer NumberOfRows = 16,
    parameter integer RowSelectWidth = 5,
    parameter integer FrameBitsPerRow = 32,
    parameter integer desync_flag = 20
) (
    input wire CLK,
    input wire resetn,
    // SPI configuration port
    input wire sck,
    input wire mosi,
    input wire ss_n,
    // Outputs to the fabric
    output wire [31:0] ConfigWriteData,
    output wire ConfigWriteStrobe,
    output wire [FrameBitsPerRow-1:0] FrameAddressRegister,
    output wire LongFrameStrobe,
    output wire [RowSelectWidth-1:0] RowSelect
);

    wire [31:0] spi_write_data;
    wire        spi_strobe;
    wire        spi_active;
    wire        fsm_reset;

    config_SPI INST_config_SPI (
        .sck(sck),
        .mosi(mosi),
        .ss_n(ss_n),
        .strobe(spi_strobe),
        .data(spi_write_data),
        .active(spi_active),
        .clk(CLK),
        .reset_n(resetn)
    );

    assign ConfigWriteData   = spi_write_data;
    assign ConfigWriteStrobe = spi_strobe;
    assign fsm_reset         = spi_active;

    ConfigFSM #(
        .NumberOfRows(NumberOfRows),
        .RowSelectWidth(RowSelectWidth),
        .FrameBitsPerRow(FrameBitsPerRow),
        .desync_flag(desync_flag)
    ) ConfigFSM_inst (
        .CLK(CLK),
        .reset_n(resetn),
        .write_data(spi_write_data),
        .write_strobe(spi_strobe),
        .fsm_reset(fsm_reset),
        .frame_address_register(FrameAddressRegister),
        .long_frame_strobe(LongFrameStrobe),
        .row_select(RowSelect)
    );

endmodule
`resetall
