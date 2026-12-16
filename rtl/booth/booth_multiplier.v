`timescale 1ns / 1ps

module booth_multiplier(
    (* DONT_TOUCH = "TRUE" *) input [3:0] a,
    (* DONT_TOUCH = "TRUE" *) input [3:0] b,
    (* DONT_TOUCH = "TRUE" *) output [7:0] result
);
    wire [7:0] pp0;
    wire [7:0] pp1;
    wire [1:0] signs;

    booth_pp_generator ppg (
        .a(a), 
        .b(b), 
        .pp0(pp0), 
        .pp1(pp1), 
        .signs(signs)
    );

    // Summing up the scaled and sign-extended partial product rows
    assign result = pp0 + pp1; 
endmodule

module booth_pp_generator(
    input  [3:0] a,
    input  [3:0] b,
    output [7:0] pp0,
    output [7:0] pp1,
    output [1:0] signs
);
    // Encoder selection signals
    wire w0_p0, w0_p1, w0_p2;
    wire w1_p0, w1_p1, w1_p2;
    
    wire [5:0] raw0, raw1;

    // Window 0 looks at {b[1], b[0], bit_before_LSB (1'b0)}
    booth_encoder enc0(.window({b[1], b[0], 1'b0}), .prod_0x(w0_p0), .prod_1x(w0_p1), .prod_2x(w0_p2), .sign(signs[0]));
    // Window 1 looks at {b[3], b[2], b[1]}
    booth_encoder enc1(.window({b[3], b[2], b[1]}), .prod_0x(w1_p0), .prod_1x(w1_p1), .prod_2x(w1_p2), .sign(signs[1]));

    booth_mux mux0(.a(a), .prod_0x(w0_p0), .prod_1x(w0_p1), .prod_2x(w0_p2), .sign(signs[0]), .pp_row(raw0));
    booth_mux mux1(.a(a), .prod_0x(w1_p0), .prod_1x(w1_p1), .prod_2x(w1_p2), .sign(signs[1]), .pp_row(raw1));

    // Sign extend and shift right to fill up the total 8-bit result bus width
    assign pp0 = {{2{raw0[5]}}, raw0};         // Row 0 shifted by 0
    assign pp1 = {raw1, 2'b00};                // Row 1 shifted by 2
    
endmodule

module booth_encoder(
    input [2:0] window, 
    output reg prod_0x, 
    output reg prod_1x, 
    output reg prod_2x, 
    output reg sign
);
    always @(*) begin
        prod_0x = 0;
        prod_1x = 0;
        prod_2x = 0;
        sign = 0;
        case(window)
            3'b000, 3'b111 : prod_0x = 1;
            3'b001, 3'b010 : prod_1x = 1;
            3'b011         : prod_2x = 1;
            3'b100         : begin sign = 1; prod_2x = 1; end
            3'b101, 3'b110 : begin sign = 1; prod_1x = 1; end
        endcase            
    end
endmodule

module booth_mux(
    input [3:0] a, 
    input prod_0x, 
    input prod_1x, 
    input prod_2x, 
    input sign, 
    output reg [5:0] pp_row
);
    reg [5:0] raw_mux_out;
    always @(*) begin
        if(prod_1x)       raw_mux_out = {{2{a[3]}}, a};    // 4-bit to 6-bit sign extension
        else if (prod_2x) raw_mux_out = {a[3], a, 1'b0};   // 1x shifted left by 1 (equating to 2x)
        else              raw_mux_out = 6'b0;
        
        if (sign) pp_row = -raw_mux_out;
        else      pp_row = raw_mux_out;
    end
endmodule