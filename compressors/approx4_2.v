`timescale 1ns / 1ps

module approx4_2( input a, input b, input c, input d, input cin, output sum, output carry, output carry_next);
    wire s1,c1,c2;
    fa fa1(.a(a),.b(b),.cin(c),.sum(s1),.cout(c1));
    assign sum = s1^d^cin;
    assign carry = (c1&d)|(d&cin)|(cin&c1);
    assign carry_next = c1;
endmodule
