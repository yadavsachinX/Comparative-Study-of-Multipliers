`timescale 1ns / 1ps

module tb_booth_dadda;
    localparam TEST_WIDTH = 8; // Change to 4 to test your 4-bit design!

    reg  [TEST_WIDTH-1:0] a;
    reg  [TEST_WIDTH-1:0] b;
    wire [(TEST_WIDTH*2)-1:0] result;

    // Conditional Instantiation based on your testing parameters
    generate
        if (TEST_WIDTH == 4) begin: switch_4bit
            booth_multiplier_4bit dut (.a(a), .b(b), .result(result));
        end else begin: switch_8bit
            booth_multiplier_8bit dut (.a(a), .b(b), .result(result));
        end
    endgenerate

    initial begin
        a = 0; b = 0; #20;

        // Test Case 1: Simple execution
        a = 3; b = 4; #20;
        $display("Time: %0t ns | %0d * %0d = %0d", $time, a, b, result);

        // Test Case 2: Max values
        a = (1 << (TEST_WIDTH-1)) - 1; // Max Positive Signed
        b = 2;
        #20;
        $display("Time: %0t ns | Signed Positive Boundary: %0d * %0d = %0d", $time, a, b, result);

        // Test Case 3: Negative boundary multipliers (2's complement checks)
        a = {TEST_WIDTH{1'b1}}; // Represents -1
        b = 4'd5;
        #20;
        $display("Time: %0t ns | Signed Negative Check (-1 * 5): Result Reg Out = %0d", $time, result);

        #40;
        $finish;
    end
endmodule