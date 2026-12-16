

// ====================================================================
// Top-Level 4-Bit Array Multiplier Module
// ====================================================================
module array_multiplier(
    input  [3:0] a,
    input  [3:0] b,
    output [7:0] result
);
    wire [3:0] pp0; 
    wire [3:0] pp1; 
    wire [3:0] pp2;
    wire [3:0] pp3;
    wire [5:0] s1;
    wire [6:0] s2;     

    // Generate Partial Products
    ppz ppk(
        .a(a), 
        .b(b), 
        .pp0(pp0), 
        .pp1(pp1), 
        .pp2(pp2), 
        .pp3(pp3)
    );
 
    // Adder Tree Stages
    row_adder_1 ra1(.pp0(pp0), .pp1(pp1), .s1(s1));
    row_adder_2 ra2(.s1(s1), .pp2(pp2), .s2(s2));
    row_adder_3 ra3(.s2(s2), .pp3(pp3), .result(result));
     
endmodule

// ====================================================================
// Partial Product Generation Unit (Optimized)
// ====================================================================
module ppz(
    input  [3:0] a,
    input  [3:0] b,
    output [3:0] pp0,
    output [3:0] pp1,
    output [3:0] pp2,  
    output [3:0] pp3
);
    // Continuous bitwise assignments (cleaner & faster for simulation)
    assign pp0 = a & {4{b[0]}};
    assign pp1 = a & {4{b[1]}};
    assign pp2 = a & {4{b[2]}};
    assign pp3 = a & {4{b[3]}};
endmodule

// ====================================================================
// Row Adder 1
// ====================================================================
module row_adder_1(
    input  [3:0] pp0,
    input  [3:0] pp1,
    output [5:0] s1
);
    wire c1, c2, c3;

    assign s1[0] = pp0[0];                            
    ha ha1(.a(pp0[1]), .b(pp1[0]), .sum(s1[1]), .cout(c1));
    fa fa1(.a(pp0[2]), .b(pp1[1]), .cin(c1), .sum(s1[2]), .cout(c2));
    fa fa2(.a(pp0[3]), .b(pp1[2]), .cin(c2), .sum(s1[3]), .cout(c3));
    ha ha2(.a(pp1[3]), .b(c3),     .sum(s1[4]), .cout(s1[5]));            

endmodule

// ====================================================================
// Row Adder 2
// ====================================================================
module row_adder_2(
    input  [5:0] s1, 
    input  [3:0] pp2, 
    output [6:0] s2
);
    wire c1, c2, c3;

    assign s2[0] = s1[0];
    assign s2[1] = s1[1];
    
    ha ha1(.a(s1[2]), .b(pp2[0]), .sum(s2[2]), .cout(c1));
    fa fa1(.a(pp2[1]), .b(s1[3]), .cin(c1), .sum(s2[3]), .cout(c2));
    fa fa2(.a(pp2[2]), .b(s1[4]), .cin(c2), .sum(s2[4]), .cout(c3));
    fa fa3(.a(pp2[3]), .b(s1[5]), .cin(c3), .sum(s2[5]), .cout(s2[6]));
    
endmodule

// ====================================================================
// Row Adder 3
// ====================================================================
module row_adder_3(
    input  [6:0] s2, 
    input  [3:0] pp3, 
    output [7:0] result
);
    wire c1, c2, c3;

    assign result[0] = s2[0];
    assign result[1] = s2[1];
    assign result[2] = s2[2];
    
    ha ha1(.a(s2[3]), .b(pp3[0]), .sum(result[3]), .cout(c1));
    fa fa1(.a(s2[4]), .b(pp3[1]), .cin(c1), .sum(result[4]), .cout(c2));
    fa fa2(.a(s2[5]), .b(pp3[2]), .cin(c2), .sum(result[5]), .cout(c3));
    fa fa3(.a(s2[6]), .b(pp3[3]), .cin(c3), .sum(result[6]), .cout(result[7]));     
    
endmodule

// ====================================================================
// Supporting Basic Primitive Modules
// ====================================================================
module ha(
    input  a,
    input  b,
    output sum,
    output cout
);
    assign sum  = a ^ b;
    assign cout = a & b;
endmodule

module fa(
    input  a,
    input  b,
    input  cin,
    output sum,
    output cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule