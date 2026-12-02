`default_nettype none

module tt_um_ihp_efpga #(
    parameter integer include_eFPGA = 1,
    parameter integer NumberOfRows = 2,
    parameter integer NumberOfCols = 7,
    parameter integer FrameBitsPerRow = 32,
    parameter integer MaxFramesPerCol = 20,
    parameter integer desync_flag = 20,
    parameter integer FrameSelectWidth = 5,
    parameter integer RowSelectWidth = 5
) (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // Always 1 when design is powered/enabled
    input  wire       clk,      // Clock
    input  wire       rst_n     // Active-low reset
);

    wire sck  = ui_in[0];
    wire mosi = ui_in[1];
    wire ss_n = ui_in[2];

    // 10 fabric inputs: 5 from ui_in[7:3] + 5 from uio_in[4:0]
    wire [9:0] fabric_in_10 = {uio_in[4:0], ui_in[7:3]};

    // 10 fabric outputs: 8 to uo_out[7:0] + 2 to uio_out[6:5]
    wire [9:0] fabric_out_10;
    assign uo_out = fabric_out_10[7:0];

    // uio direction & output values:
    // uio[4:0] = inputs (uio_oe = 0)
    // uio[6:5] = outputs (uio_oe = 1, driven by fabric_out_10[9:8])
    // uio[7]   = unused (uio_oe = 0, uio_out = 0)
    assign uio_oe  = 8'b0110_0000;
    assign uio_out = {1'b0, fabric_out_10[9:8], 5'b00000};

    // Internal eFPGA IO wires (5 tiles x 4 BELs x 3 signals = 60 wires)
    wire [4:0] A_EN_top, A_IN_top, A_OUT_top;
    wire [4:0] B_EN_top, B_IN_top, B_OUT_top;
    wire [4:0] C_EN_top, C_IN_top, C_OUT_top;
    wire [4:0] D_EN_top, D_IN_top, D_OUT_top;

    // Tie 10 inputs to A_OUT_top and B_OUT_top; tie unused inputs low (0)
    assign A_OUT_top = fabric_in_10[4:0];
    assign B_OUT_top = fabric_in_10[9:5];
    assign C_OUT_top = 5'b00000;
    assign D_OUT_top = 5'b00000;

    // Take 10 outputs from A_IN_top and B_IN_top
    assign fabric_out_10[4:0] = A_IN_top;
    assign fabric_out_10[9:5] = B_IN_top;

    // Tie off unused outputs/enables cleanly so lint tools do not flag undriven/unused nets
    wire [19:0] unused_efpga_signals = {
        A_EN_top, B_EN_top, C_EN_top, D_EN_top,
        C_IN_top, D_IN_top
    };
    wire unused_efpga_reduce = ^unused_efpga_signals;
    wire unused_tt_inputs    = ena ^ (&uio_in[7:5]);

    eFPGA_top #(
        .include_eFPGA(include_eFPGA),
        .NumberOfRows(NumberOfRows),
        .NumberOfCols(NumberOfCols),
        .FrameBitsPerRow(FrameBitsPerRow),
        .MaxFramesPerCol(MaxFramesPerCol),
        .desync_flag(desync_flag),
        .FrameSelectWidth(FrameSelectWidth),
        .RowSelectWidth(RowSelectWidth)
    ) eFPGA_top_inst (
        .A_EN_top(A_EN_top),
        .A_IN_top(A_IN_top),
        .A_OUT_top(A_OUT_top),
        .B_EN_top(B_EN_top),
        .B_IN_top(B_IN_top),
        .B_OUT_top(B_OUT_top),
        .C_EN_top(C_EN_top),
        .C_IN_top(C_IN_top),
        .C_OUT_top(C_OUT_top),
        .D_EN_top(D_EN_top),
        .D_IN_top(D_IN_top),
        .D_OUT_top(D_OUT_top),
        .CLK(clk),
        .resetn(rst_n),
        .sck(sck),
        .mosi(mosi),
        .ss_n(ss_n)
    );

endmodule

`resetall
