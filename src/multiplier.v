
module signed_multiplier (
    input                   clk,
    input                   rst_n,
    input                   valid_in,
    input  signed [15:0]    a,
    input  signed [8:0]     b,
    output reg              valid_out,
    output reg signed [24:0] result
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            result <= 0;
            valid_out <= 0;
        end
        else if (valid_in) begin
            result <= a * b;
            valid_out <= 1'b1;
        end
        else begin
            valid_out <= 1'b0;
        end
    end

endmodule