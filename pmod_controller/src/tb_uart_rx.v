`timescale 1ns / 1ps


module tb_uart_rx;

    localparam BIT_PERIOD = 8680;

    reg        clk;
    reg        rst_n;
    reg        rx;
    wire [7:0] rx_data;
    wire       rx_valid;

    uart_rx dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .rx      (rx),
        .rx_data (rx_data),
        .rx_valid(rx_valid)
    );

    task send_byte;
        input [7:0] data;
        integer i;
        begin
            // 1. старт бит
            rx = 1'b0;
            #(BIT_PERIOD);

            // 2. биты данных
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(BIT_PERIOD);
            end

            // 3. стоп бит
            rx = 1'b1;
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        clk = 0;
        forever #18.5 clk = ~clk;
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_uart_rx);

        rst_n = 0;
        #100;

        rst_n = 1;
        rx    = 1;
        #100;

        send_byte(8'hA5);
        #1000;
        send_byte(8'h3C);
        #1000;

        $finish;
    end

endmodule
