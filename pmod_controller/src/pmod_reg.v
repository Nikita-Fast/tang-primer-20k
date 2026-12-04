

module pmod_reg (
    input  wire       clk,
    input  wire       rst_n,    // Active-low reset
    input  wire       we,       // Write Enable
    input  wire [7:0] data_in,
    output reg  [7:0] pmod_out
);

    always @(posedge clk) begin
        if (!rst_n) begin
            pmod_out <= 8'h00;
        end else begin
            if (we) begin
                pmod_out <= data_in;
            end
        end
    end

endmodule
