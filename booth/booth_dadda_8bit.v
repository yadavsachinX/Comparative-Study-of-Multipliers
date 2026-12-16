`timescale 1ns / 1ps

// ====================================================================
// 1. TOP LEVEL MODULE: Booth 8-Bit Multiplier
// ====================================================================
module booth_multiplier_8bit(
    (* DONT_TOUCH = "TRUE" *) input [7:0] a,
    (* DONT_TOUCH = "TRUE" *) input [7:0] b,
    (* DONT_TOUCH = "TRUE" *) output [15:0] result
);
    wire [15:0] pp0, pp1, pp2, pp3;
    wire [3:0] signs;

    // Instantiate the Partial Product Generator
    booth_pp_generator_8bit ppg (
        .a(a), .b(b), 
        .pp0(pp0), .pp1(pp1), .pp2(pp2), .pp3(pp3), 
        .signs(signs)
    );

    // Final Vector Addition:
    // Adds the 4 sign-extended rows alongside their respective LSB +1 correction bits
        assign result = pp0 + pp1 + pp2 + pp3
              + {15'b0, signs[0]}
              + {14'b0, signs[1], 2'b0}
              + {13'b0, signs[2], 4'b0}
              + {12'b0, signs[3], 6'b0};
endmodule

// ====================================================================
// 2. PARTIAL PRODUCT GENERATOR (PPG)
// ====================================================================
module booth_pp_generator_8bit(
    input  [7:0] a,
    input  [7:0] b,
    output [15:0] pp0,
    output [15:0] pp1,
    output [15:0] pp2,
    output [15:0] pp3,
    output [3:0]  signs
);
    wire w0_p0, w0_p1, w0_p2;
    wire w1_p0, w1_p1, w1_p2;
    wire w2_p0, w2_p1, w2_p2;
    wire w3_p0, w3_p1, w3_p2;

    wire [8:0] raw0, raw1, raw2, raw3;
    wire sb0, sb1, sb2, sb3;   // <-- true sign bits, pre-inversion

    booth_encoder enc0(.window({b[1], b[0], 1'b0}), .prod_0x(w0_p0), .prod_1x(w0_p1), .prod_2x(w0_p2), .sign(signs[0]));
    booth_encoder enc1(.window({b[3], b[2], b[1]}), .prod_0x(w1_p0), .prod_1x(w1_p1), .prod_2x(w1_p2), .sign(signs[1]));
    booth_encoder enc2(.window({b[5], b[4], b[3]}), .prod_0x(w2_p0), .prod_1x(w2_p1), .prod_2x(w2_p2), .sign(signs[2]));
    booth_encoder enc3(.window({b[7], b[6], b[5]}), .prod_0x(w3_p0), .prod_1x(w3_p1), .prod_2x(w3_p2), .sign(signs[3]));

    // Note the added .sign_bit() port
    booth_mux_8bit mux0(.a(a), .prod_0x(w0_p0), .prod_1x(w0_p1), .prod_2x(w0_p2), .sign(signs[0]), .pp_row(raw0), .sign_bit(sb0));
    booth_mux_8bit mux1(.a(a), .prod_0x(w1_p0), .prod_1x(w1_p1), .prod_2x(w1_p2), .sign(signs[1]), .pp_row(raw1), .sign_bit(sb1));
    booth_mux_8bit mux2(.a(a), .prod_0x(w2_p0), .prod_1x(w2_p1), .prod_2x(w2_p2), .sign(signs[2]), .pp_row(raw2), .sign_bit(sb2));
    booth_mux_8bit mux3(.a(a), .prod_0x(w3_p0), .prod_1x(w3_p1), .prod_2x(w3_p2), .sign(signs[3]), .pp_row(raw3), .sign_bit(sb3));

    // Sign-extend using the TRUE sign bit (pre-inversion), then shift
    assign pp0 = {{7{sb0}}, raw0};
    assign pp1 = {{5{sb1}}, raw1, 2'b00};
    assign pp2 = {{3{sb2}}, raw2, 4'b0000};
    assign pp3 = {{1{sb3}}, raw3, 6'b000000};
endmodule

// ====================================================================
// 3. RADIX-4 BOOTH MULTIPLEXER (9-Bit Vector Width)
// ====================================================================
module booth_mux_8bit(
    input  [7:0] a,
    input  prod_0x,
    input  prod_1x,
    input  prod_2x,
    input  sign,
    output reg [8:0] pp_row,
    output reg       sign_bit   // <-- NEW: true sign bit before inversion
);
    reg [8:0] raw_mux_out;

    always @(*) begin
        if (prod_1x)       raw_mux_out = {a[7], a};   // sign-extended 1x
        else if (prod_2x)  raw_mux_out = {a, 1'b0};   // unsigned shift for 2x
        else               raw_mux_out = 9'b0;

        // Capture the TRUE arithmetic sign before any inversion
        sign_bit = raw_mux_out[8];

        if (sign) pp_row = ~raw_mux_out;
        else      pp_row = raw_mux_out;
    end
endmodule

// ====================================================================
// 4. RADIX-4 BOOTH ENCODER (3-Bit Window Scanning)
// ====================================================================
module booth_encoder(
    input [2:0] window, 
    output reg prod_0x, 
    output reg prod_1x, 
    output reg prod_2x, 
    output reg sign
);
    always @(*) begin
        prod_0x = 0; prod_1x = 0; prod_2x = 0; sign = 0;
        case(window)
            3'b000, 3'b111 : prod_0x = 1;
            3'b001, 3'b010 : prod_1x = 1;
            3'b011         : prod_2x = 1;
            3'b100         : begin sign = 1; prod_2x = 1; end
            3'b101, 3'b110 : begin sign = 1; prod_1x = 1; end
        endcase            
    end
endmodule