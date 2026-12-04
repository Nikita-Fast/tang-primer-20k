`timescale 1ns / 1ps

module tb_pmod_reg;

    reg        clk;
    reg        rst_n;  // Active-low reset
    reg        we;  // Write Enable
    reg  [7:0] data_in;
    wire [7:0] pmod_out;

    pmod_reg dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .we      (we),
        .data_in (data_in),
        .pmod_out(pmod_out)
    );

    initial begin
        clk = 0;
        forever #18.5 clk = ~clk;
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_pmod_reg);

        rst_n = 0;
        we    = 0;

        #50;
        rst_n = 1;

        #10;
        data_in = 8'hA5;

        #30;
        we = 1;

        #37;
        we      = 0;
        data_in = 8'h3C;

        #100;
        $finish;
    end

    initial begin
        $monitor("Time=%0t | rst_n=%b | we=%b | data_in=%b | pmod_out=%b", $time, rst_n, we,
                 data_in, pmod_out);
    end

endmodule
