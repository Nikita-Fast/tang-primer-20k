

module top (
    input wire clk,
    input wire rst_n,
    input wire rx,
    output wire [7:0] pmod_pins,
    output wire [5:0] leds
);

wire rx_valid;
wire [7:0] rx_data;
wire [7:0] reg_out;

uart_rx u_uart_rx (
    .clk(clk),
    .rst_n(rst_n),
    .rx(rx),
    .rx_data(rx_data),
    .rx_valid(rx_valid)
);

pmod_reg u_pmod_reg (
    .clk (clk),
    .rst_n (rst_n),
    .we (rx_valid),
    .data_in (rx_data),
    .pmod_out (reg_out)
);

assign leds = ~reg_out[5:0];

genvar i;

generate
    for (i = 0; i < 8; i = i + 1) begin : gen_gnd_or_highz
        // если в reg_out[i] записана 1, то пин притягивается к земле, а если 0, то пин переводится в состояние High-z
        assign pmod_pins[i] = reg_out[i] ? 1'b0 : 1'bz;
    end
endgenerate

endmodule