`timescale 1ns / 1ps

module tb_dadda;

    reg  [7:0] a;
    reg  [7:0] b;
    wire [15:0] result;

    integer i, j;
    integer errors;

    dadda_reduction_tree dut (
        .a(a),
        .b(b),
        .result(result)
    );

    initial begin
        errors = 0;
        a = 0;
        b = 0;
        #10;

        // Math sweeps across standard values to verify integrity
        for(i = 0; i < 256; i = i + 1) begin
            for(j = 0; j < 256; j = j + 1) begin

                a = i;
                b = j;
                #1; // Wait 1ns for combinational gate evaluation

                if(result !== (i*j)) begin
                    $display(
                        "ERROR Mismatch: a=%0d b=%0d expected=%0d got=%0d",
                        i, j, i*j, result
                    );
                    errors = errors + 1;
                end
            end
        end

        if(errors == 0)
            $display("🚀 PASS: All 65,536 8-bit test cases passed flawlessly!");
        else
            $display("❌ FAIL: Found %0d errors in implementation.", errors);

        $finish;
    end

endmodule