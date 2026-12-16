module booth_encoder(input [2:0] window, output reg prod_0x, output reg prod_1x, output reg prod_2x, output reg sign);
    always@(*) begin
        prod_0x = 0;
        prod_1x = 0;
        prod_2x = 0;
        sign = 0;
        case(window)
            3'b000, 3'b111 : prod_0x = 1;
            3'b001, 3'b010 : prod_1x = 1;
            3'b011 : prod_2x = 1;
            3'b100 : begin sign = 1; prod_2x = 1; end
            3'b101, 3'b110 : begin sign = 1; prod_1x = 1; end
            endcase            
        end
endmodule