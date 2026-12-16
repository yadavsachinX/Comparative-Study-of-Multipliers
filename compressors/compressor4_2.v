`timescale 1ns / 1ps
module compressor4_2( input a, input b, input c, input d, input cin, output sum, output carry, output carry_next);

    wire s1,c1,c2;
    fa fa1(.a(a),.b(b),.cin(c),.sum(s1),.cout(c1));
    fa fa2(.a(s1),.b(d),.cin(cin),.sum(sum),.cout(c2));
    assign carry = c2;
    assign carry_next  = c1;
endmodule
