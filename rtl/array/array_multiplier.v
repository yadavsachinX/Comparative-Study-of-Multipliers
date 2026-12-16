`timescale 1ns / 1ps

(* dont_touch = "true" *)
module array_multiplier #(
    parameter N = 4
)(
    input  [N-1:0]     a,
    input  [N-1:0]     b,
    output [(N*2)-1:0] result
);
    wire [N-1:0] pp [0:N-1];

    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : pp_rows
            for (j = 0; j < N; j = j + 1) begin : pp_cols
                assign pp[i][j] = a[j] & b[i];
            end
        end
    endgenerate

    wire [N:0] run_sum [0:N-1];  // N+1 bits: N sum bits + 1 carry

    assign run_sum[0] = {1'b0, pp[0]};
    assign result[0]  = pp[0][0];

    generate
        for (i = 1; i < N; i = i + 1) begin : row_adders
            wire [N-1:0] carry;
            wire [N-1:0] sum;

            ha ha_0(
                .a(run_sum[i-1][1]),
                .b(pp[i][0]),
                .sum(sum[0]),
                .cout(carry[0])
            );

            for (j = 1; j < N-1; j = j + 1) begin : middle_cells
                fa fa_j(
                    .a(run_sum[i-1][j+1]),
                    .b(pp[i][j]),
                    .cin(carry[j-1]),
                    .sum(sum[j]),
                    .cout(carry[j])
                );
            end

            fa fa_msb(
                .a(run_sum[i-1][N]),
                .b(pp[i][N-1]),
                .cin(carry[N-2]),
                .sum(sum[N-1]),
                .cout(carry[N-1])
            );

            assign run_sum[i] = {carry[N-1], sum};
            assign result[i]  = run_sum[i][0];
        end
    endgenerate

    generate
        for (j = 1; j <= N; j = j + 1) begin : final_bits
            assign result[N-1+j] = run_sum[N-1][j];
        end
    endgenerate

