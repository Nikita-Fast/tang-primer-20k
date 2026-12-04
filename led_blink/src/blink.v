

module blink (
    input  wire clk,
    output reg  led = 1'b0
);

    // 27_000_000 тактов в секунду -> 13_500_000 для 0.5 сек
    localparam MAX_COUNT = 24'd13_499_999;

    reg [23:0] counter = 24'd0;

    always @(posedge clk) begin
        if (counter == MAX_COUNT) begin
            counter <= 24'd0;
            led     <= ~led;
        end else begin
            counter <= counter + 24'd1;
        end
    end

endmodule
