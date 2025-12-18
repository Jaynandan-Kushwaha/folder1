// ==================================================
// Ultra-safe blackbox stubs for Synopsys DC
// (Scalar-only, netlist-reader compatible)
// ==================================================

`timescale 1ns/1ps

// --------------------------------------------------
// RAM blackboxes (SCALAR SAFE)
// --------------------------------------------------
module RAM128 (
    CLK,
    EN0,
    VGND,
    VPWR,
    A0,
    Di0,
    WE0,
    Do0
);
    input CLK;
    input EN0;
    input VGND;
    input VPWR;
    input A0;
    input Di0;
    input WE0;
    output Do0;
endmodule


module RAM256 (
    CLK,
    EN0,
    A0,
    Di0,
    WE0,
    Do0,
    VPWR,
    VGND
);
    input CLK;
    input EN0;
    input A0;
    input Di0;
    input WE0;
    output Do0;
    inout VPWR;
    inout VGND;
endmodule


// --------------------------------------------------
// IO PAD blackboxes (SCALAR SAFE)
// --------------------------------------------------
module pc3b03ed_wrapper (
    IN,
    OUT,
    PAD,
    INPUT_DIS,
    OUT_EN_N,
    dm
);
    input  IN;
    output OUT;
    inout  PAD;
    input  INPUT_DIS;
    input  OUT_EN_N;
    input  dm;
endmodule


module pc3d01_wrapper (
    CIN,
    PAD
);
    input CIN;
    inout PAD;
endmodule

// ==================================================
// End of file
// ==================================================

