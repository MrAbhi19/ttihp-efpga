module eFPGA_top
    #(
        parameter include_eFPGA=1,
        parameter NumberOfRows=2,
        parameter NumberOfCols=7,
        parameter FrameBitsPerRow=32,
        parameter MaxFramesPerCol=20,
        parameter desync_flag=20,
        parameter FrameSelectWidth=5,
        parameter RowSelectWidth=5
    )
    (
        //External IO port
        output  [4:0] A_EN_top,
        output  [4:0] A_IN_top,
        input  [4:0] A_OUT_top,
        output  [4:0] B_EN_top,
        output  [4:0] B_IN_top,
        input  [4:0] B_OUT_top,
        output  [4:0] C_EN_top,
        output  [4:0] C_IN_top,
        input  [4:0] C_OUT_top,
        output  [4:0] D_EN_top,
        output  [4:0] D_IN_top,
        input  [4:0] D_OUT_top,
        //Config related ports
        input  CLK,
        input  resetn,
        input  sck,
        input  mosi,
        input  ss_n
);

 //Signal declarations
wire[(NumberOfRows*FrameBitsPerRow)-1:0] FrameRegister;
wire[(MaxFramesPerCol*NumberOfCols)-1:0] FrameSelect;
wire[(FrameBitsPerRow*(NumberOfRows+2))-1:0] FrameData;
wire[FrameBitsPerRow-1:0] FrameAddressRegister;
wire LongFrameStrobe;
wire[31:0] LocalWriteData;
wire LocalWriteStrobe;
wire[RowSelectWidth-1:0] RowSelect;
`ifndef EMULATION

eFPGA_Config
    #(
    .RowSelectWidth(RowSelectWidth),
    .NumberOfRows(NumberOfRows),
    .desync_flag(desync_flag),
    .FrameBitsPerRow(FrameBitsPerRow)
    )
    eFPGA_Config_inst
    (
    .CLK(CLK),
    .resetn(resetn),
    .sck(sck),
    .mosi(mosi),
    .ss_n(ss_n),
    .ConfigWriteData(LocalWriteData),
    .ConfigWriteStrobe(LocalWriteStrobe),
    .FrameAddressRegister(FrameAddressRegister),
    .LongFrameStrobe(LongFrameStrobe),
    .RowSelect(RowSelect)
);


Frame_Data_Reg
    #(
    .FrameBitsPerRow(FrameBitsPerRow),
    .RowSelectWidth(RowSelectWidth),
    .Row(1)
    )
    inst_Frame_Data_Reg_0
    (
    .FrameData_I(LocalWriteData),
    .FrameData_O(FrameRegister[0*FrameBitsPerRow+FrameBitsPerRow-1:0*FrameBitsPerRow]),
    .RowSelect(RowSelect),
    .CLK(CLK)
);

Frame_Data_Reg
    #(
    .FrameBitsPerRow(FrameBitsPerRow),
    .RowSelectWidth(RowSelectWidth),
    .Row(2)
    )
    inst_Frame_Data_Reg_1
    (
    .FrameData_I(LocalWriteData),
    .FrameData_O(FrameRegister[1*FrameBitsPerRow+FrameBitsPerRow-1:1*FrameBitsPerRow]),
    .RowSelect(RowSelect),
    .CLK(CLK)
);


Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(0)
    )
    inst_Frame_Select_0
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[0*MaxFramesPerCol+MaxFramesPerCol-1:0*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(1)
    )
    inst_Frame_Select_1
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[1*MaxFramesPerCol+MaxFramesPerCol-1:1*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(2)
    )
    inst_Frame_Select_2
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[2*MaxFramesPerCol+MaxFramesPerCol-1:2*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(3)
    )
    inst_Frame_Select_3
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[3*MaxFramesPerCol+MaxFramesPerCol-1:3*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(4)
    )
    inst_Frame_Select_4
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[4*MaxFramesPerCol+MaxFramesPerCol-1:4*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(5)
    )
    inst_Frame_Select_5
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[5*MaxFramesPerCol+MaxFramesPerCol-1:5*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);

Frame_Select
    #(
    .MaxFramesPerCol(MaxFramesPerCol),
    .FrameSelectWidth(FrameSelectWidth),
    .Col(6)
    )
    inst_Frame_Select_6
    (
    .FrameStrobe_I(FrameAddressRegister[MaxFramesPerCol-1:0]),
    .FrameStrobe_O(FrameSelect[6*MaxFramesPerCol+MaxFramesPerCol-1:6*MaxFramesPerCol]),
    .FrameSelect(FrameAddressRegister[FrameBitsPerRow-1:FrameBitsPerRow-FrameSelectWidth]),
    .FrameStrobe(LongFrameStrobe)
);


`endif
eFPGA eFPGA_inst (
    .Tile_X1Y3_A_EN_top(A_EN_top[0]),
    .Tile_X2Y3_A_EN_top(A_EN_top[1]),
    .Tile_X3Y3_A_EN_top(A_EN_top[2]),
    .Tile_X4Y3_A_EN_top(A_EN_top[3]),
    .Tile_X5Y3_A_EN_top(A_EN_top[4]),
    .Tile_X1Y3_A_IN_top(A_IN_top[0]),
    .Tile_X2Y3_A_IN_top(A_IN_top[1]),
    .Tile_X3Y3_A_IN_top(A_IN_top[2]),
    .Tile_X4Y3_A_IN_top(A_IN_top[3]),
    .Tile_X5Y3_A_IN_top(A_IN_top[4]),
    .Tile_X1Y3_A_OUT_top(A_OUT_top[0]),
    .Tile_X2Y3_A_OUT_top(A_OUT_top[1]),
    .Tile_X3Y3_A_OUT_top(A_OUT_top[2]),
    .Tile_X4Y3_A_OUT_top(A_OUT_top[3]),
    .Tile_X5Y3_A_OUT_top(A_OUT_top[4]),
    .Tile_X1Y3_B_EN_top(B_EN_top[0]),
    .Tile_X2Y3_B_EN_top(B_EN_top[1]),
    .Tile_X3Y3_B_EN_top(B_EN_top[2]),
    .Tile_X4Y3_B_EN_top(B_EN_top[3]),
    .Tile_X5Y3_B_EN_top(B_EN_top[4]),
    .Tile_X1Y3_B_IN_top(B_IN_top[0]),
    .Tile_X2Y3_B_IN_top(B_IN_top[1]),
    .Tile_X3Y3_B_IN_top(B_IN_top[2]),
    .Tile_X4Y3_B_IN_top(B_IN_top[3]),
    .Tile_X5Y3_B_IN_top(B_IN_top[4]),
    .Tile_X1Y3_B_OUT_top(B_OUT_top[0]),
    .Tile_X2Y3_B_OUT_top(B_OUT_top[1]),
    .Tile_X3Y3_B_OUT_top(B_OUT_top[2]),
    .Tile_X4Y3_B_OUT_top(B_OUT_top[3]),
    .Tile_X5Y3_B_OUT_top(B_OUT_top[4]),
    .Tile_X1Y3_C_EN_top(C_EN_top[0]),
    .Tile_X2Y3_C_EN_top(C_EN_top[1]),
    .Tile_X3Y3_C_EN_top(C_EN_top[2]),
    .Tile_X4Y3_C_EN_top(C_EN_top[3]),
    .Tile_X5Y3_C_EN_top(C_EN_top[4]),
    .Tile_X1Y3_C_IN_top(C_IN_top[0]),
    .Tile_X2Y3_C_IN_top(C_IN_top[1]),
    .Tile_X3Y3_C_IN_top(C_IN_top[2]),
    .Tile_X4Y3_C_IN_top(C_IN_top[3]),
    .Tile_X5Y3_C_IN_top(C_IN_top[4]),
    .Tile_X1Y3_C_OUT_top(C_OUT_top[0]),
    .Tile_X2Y3_C_OUT_top(C_OUT_top[1]),
    .Tile_X3Y3_C_OUT_top(C_OUT_top[2]),
    .Tile_X4Y3_C_OUT_top(C_OUT_top[3]),
    .Tile_X5Y3_C_OUT_top(C_OUT_top[4]),
    .Tile_X1Y3_D_EN_top(D_EN_top[0]),
    .Tile_X2Y3_D_EN_top(D_EN_top[1]),
    .Tile_X3Y3_D_EN_top(D_EN_top[2]),
    .Tile_X4Y3_D_EN_top(D_EN_top[3]),
    .Tile_X5Y3_D_EN_top(D_EN_top[4]),
    .Tile_X1Y3_D_IN_top(D_IN_top[0]),
    .Tile_X2Y3_D_IN_top(D_IN_top[1]),
    .Tile_X3Y3_D_IN_top(D_IN_top[2]),
    .Tile_X4Y3_D_IN_top(D_IN_top[3]),
    .Tile_X5Y3_D_IN_top(D_IN_top[4]),
    .Tile_X1Y3_D_OUT_top(D_OUT_top[0]),
    .Tile_X2Y3_D_OUT_top(D_OUT_top[1]),
    .Tile_X3Y3_D_OUT_top(D_OUT_top[2]),
    .Tile_X4Y3_D_OUT_top(D_OUT_top[3]),
    .Tile_X5Y3_D_OUT_top(D_OUT_top[4]),
    .UserCLK(CLK),
    .FrameData(FrameData),
    .FrameStrobe(FrameSelect)
);


assign FrameData = {32'h12345678,FrameRegister,32'h12345678};
endmodule
