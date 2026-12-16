`timescale 1ns / 1ps

module fa(input a, input b, input cin, output reg sum, output reg cout);
    always@(*) begin
    sum = a ^ b ^cin;
    cout = (a & b) | (b & cin) | (cin & a);
    end
endmodule

module pp(input [3:0] a, input [3:0] b, output reg [3:0][3:0] pp);
    integer i,j;
    always@(*) begin
    for (i = 0; i < 4; i = i + 1) begin
        for (j = 0; j < 4; j = j + 1)
            pp[i][j] = a[i] & b[j];
     end
    end
endmodule

module dadda_reduction_tree(input [3:0] a, input [3:0] b, output [7:0] result);
    wire s1_c3, c1_c4, s1_c4, c1_c5, s2_c2, c1_c3, s2_c3, c2_c4, s2_c4, c3_c5, s2_c5, c4_c6; 
    wire [3:0][3:0] pp_wire;
    pp pp1(.a(a),.b(b),.pp(pp_wire));
    fa fa1(.a(pp_wire[3][0]),.b(pp_wire[2][1]),.cin(pp_wire[1][2]),.sum(s1_c3),.cout(c1_c4));
    fa fa2(.a(pp_wire[3][1]), .b(pp_wire[2][2]), .cin(pp_wire[1][3]), .sum(s1_c4), .cout(c1_c5));
    fa fa3(.a( pp_wire[2][0]),.b(pp_wire[1][1]),.cin(pp_wire[0][2]),.sum(s2_c2),.cout(c1_c3));
    fa fa4(.a(s1_c3),.b(pp_wire[0][3]),.cin(c1_c3),.sum(s2_c3),.cout(c2_c4)); 
    fa fa5(.a(s1_c4), .b(c1_c4),.cin(c2_c4),.sum(s2_c4),.cout(c3_c5));
    fa fa6(.a(pp_wire[3][2]),.b(pp_wire[2][3]),.cin(c1_c5),.sum(s2_c5),.cout(c4_c6));
    assign result = {pp_wire[3][3], s2_c5, s2_c4, s2_c3, s2_c2, pp_wire[1][0], pp_wire[0][0]}
              + { c4_c6, c3_c5, 1'b0, 1'b0, 1'b0, pp_wire[0][1], 1'b0};
    endmodule  