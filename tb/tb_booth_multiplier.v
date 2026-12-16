`timescale 1ns / 1ps

module tb_booth_multiplier;
    reg [3:0] a;
    reg [3:0] b;
    wire [7:0] result;

    booth_multiplier dut(.a(a), .b(b), .result(result));

    initial begin
        $dumpfile("booth.vcd");
        $dumpvars(0, tb_booth_multiplier);  
        
        a = 0; b = 0;
        #10 $display("a=%0d b=%0d result=%0d (expected 0)", a, b, result);
        
        a = 4'd1; b = 4'd1;
        #10 $display("a=%0d b=%0d result=%0d (expected 1)", a, b, result);
        
        // Maximum signed positive boundary value for 4-bit (7 * 7)
        a = 4'd7; b = 4'd7;
        #10 $display("a=%0d b=%0d result=%0d (expected 49)", a, b, result);
        
        // Signed edge cases: 4'hF is -1 in 2's complement
        a = 4'hF; b = 4'h1; // -1 × 1 = -1
        #10 $display("a=%0d b=%0d result=%0d (expected 255 unsigned / -1 signed)", a, b, result);
        
        // Signed edge cases: 4'hE is -2 in 2's complement
        a = 4'hE; b = 4'h2; // -2 × 2 = -4
        #10 $display("a=%0d b=%0d result=%0d (expected 252 unsigned / -4 signed)", a, b, result);      
        
        #10 $finish;
    end
endmodule