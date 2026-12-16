`timescale 1ns / 1ps
module compressor5_2( input a,  input b, input c, input d, input e, input cin, output sum, output carry, output carry_next, output carry_next2);
    
    wire s1, s2, c1, c2, c3;
    fa fa1(.a(a),.b(b),.cin(c),.sum(s1),.cout(c1));
    fa fa2(.a(s1),.b(d),.cin(e),.sum(s2),.cout(c2));
    fa fa3(.a(s2),.b(cin),.cin(1'b0),.sum(sum),.cout(c3));
    assign carry = c3;
    assign carry_next = c2;
    assign carry_next2 = c1;
endmodule