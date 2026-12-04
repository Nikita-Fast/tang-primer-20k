


module uart_rx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       rx,
    output reg  [7:0] rx_data,
    output reg        rx_valid
);

    localparam S_IDLE = 2'd0;
    localparam S_START = 2'd1;
    localparam S_DATA = 2'd2;
    localparam S_STOP = 2'd3;

    localparam CLKS_PER_BIT = 234; // 27 MHz / 115200 = 234.375 берем ближайшее целое
    localparam HALF_BIT = 117;

    // синхронный детектор фронта сигнала rx
    reg rx_sync1, rx_sync2, rx_sync3;

    reg [1:0] state = S_IDLE;
    reg [7:0] cnt = 8'h00;
    reg [2:0] data_bit_cnt = 3'd0;

    always @(posedge clk) begin
        if (!rst_n) begin
            state        <= S_IDLE;
            cnt          <= 8'h00;
            data_bit_cnt <= 3'd0;
            rx_valid     <= 1'b0;
            rx_data      <= 8'h00;
            rx_sync1     <= 1'b1;
            rx_sync2     <= 1'b1;
            rx_sync3     <= 1'b1;
        end else begin

            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
            rx_sync3 <= rx_sync2;

            case (state)
                S_IDLE: begin
                    rx_valid <= 0;

                    if (rx_sync3 && !rx_sync2) begin
                        // обнаружили нисходящий фронт rx (старт бит)
                        state <= S_START;
                    end
                end

                S_START: begin
                    // доходим до середины стартового бита
                    if (cnt == HALF_BIT - 1) begin
                        // проверяем, что уровень 0 и что это настоящий старт бит
                        if (!rx_sync2) begin
                            state <= S_DATA;
                            cnt   <= 0;
                        end else begin
                            // это была случайная помеха - возвращаемся в S_IDLE
                            state <= S_IDLE;
                            cnt   <= 0;
                        end
                    end else begin
                        cnt <= cnt + 1;
                    end
                end

                S_DATA: begin
                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt                   <= 0;

                        // сэмплируем бит данных
                        rx_data[data_bit_cnt] <= rx_sync2;

                        if (data_bit_cnt == 3'd7) begin
                            // считали все 8 бит UART-кадра
                            data_bit_cnt <= 0;
                            state        <= S_STOP;
                        end else begin
                            data_bit_cnt <= data_bit_cnt + 1;
                        end
                    end else begin
                        cnt <= cnt + 1;
                    end
                end

                S_STOP: begin
                    // дошли до середины стоп бита и проверяем уровень сигнала
                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt   <= 0;
                        state <= S_IDLE;

                        if (rx_sync2) begin
                            rx_valid <= 1;
                        end

                    end else begin
                        cnt <= cnt + 1;
                    end
                end

                // ИИ, объясни зачем эта ветка?
                default: begin
                    state <= S_IDLE;
                end

            endcase
        end

    end

endmodule
