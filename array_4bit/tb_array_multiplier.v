`timescale 1ns/1ps

module tb_array_multiplier;
    // Inputs
    reg [3:0] a;
    reg [3:0] b;
    // Outputs
    wire [7:0] result;

    // Instantiate the Unit Under Test (UUT)
    // Note: Kept instance name as 'dut' to match your setup!
    array_multiplier dut (
        .a(a), 
        .b(b), 
        .result(result)
    );

    initial begin
        // Initialize inputs
        a = 0; b = 0;
        #20;

        // Test Case 1: Simple small numbers
        a = 4'd3; b = 4'd4; #20;
        $display("Time: %0t ns | %0d * %0d = %0d (Expected 12)", $time, a, b, result);

        // Test Case 2: Mid-range values
        a = 4'd7; b = 4'd8; #20;
        $display("Time: %0t ns | %0d * %0d = %0d (Expected 56)", $time, a, b, result);

        // Test Case 3: Multiplying by zero
        a = 4'd12; b = 4'd0; #20;
        $display("Time: %0t ns | %0d * %0d = %0d (Expected 0)", $time, a, b, result);

        // Test Case 4: Max value boundary case (15 * 15)
        a = 4'd15; b = 4'd15; #20;
        $display("Time: %0t ns | %0d * %0d = %0d (Expected 225)", $time, a, b, result);

        // Give the Tcl console a 50ns window to run close_saif safely
        #50;
        $display("--- Testbench Sequence Completed ---");
        $finish;
    end
      
endmodule