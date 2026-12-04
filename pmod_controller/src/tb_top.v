`timescale 1ns / 1ps

module tb_top;

    localparam BIT_PERIOD = 8680;

    reg        clk;
    reg        rst_n;
    reg        rx;
    // если нужно вместо Z увидеть подтяжку к 3.3 V, то заменить wire на tri1
    wire [7:0] pmod_pins;
    wire [5:0] leds;

    top dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .rx       (rx),
        .pmod_pins(pmod_pins),
        .leds     (leds)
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
        $dumpvars(0, tb_top);

        rx    = 1;
        rst_n = 0;
        #100;

        rst_n = 1;
        #100;

        send_byte(8'h00);
        #1000;
        send_byte(8'h01);
        #1000;
        send_byte(8'h02);
        #1000;
        send_byte(8'h04);
        #1000;
        send_byte(8'h08);
        #1000;
        send_byte(8'h0B);
        #1000;

        $finish;
    end

endmodule
