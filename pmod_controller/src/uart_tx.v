

module uart_tx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] tx_data,
    input  wire       tx_start,
    output reg        tx,
    output reg        busy
);

    localparam S_IDLE = 2'd0;
    localparam S_START = 2'd1;
    localparam S_DATA = 2'd2;
    localparam S_STOP = 2'd3;

    localparam CLKS_PER_BIT = 234; // 27 MHz / 115200 = 234.375 берем ближайшее целое

    reg [1:0] state = S_IDLE;
    reg [7:0] cnt = 8'h00;
    reg [2:0] data_bit_cnt = 3'd0;
    reg [7:0] shift_reg = 8'h00;
    reg       tx_start_sync = 1'b0;

    always @(posedge clk) begin
        if (!rst_n) begin
            state         <= S_IDLE;
            cnt           <= 8'h00;
            data_bit_cnt  <= 3'd0;
            shift_reg     <= 8'h00;
            tx_start_sync <= 1'b0;
            tx            <= 1'b1;
            busy          <= 1'b0;
        end else begin
            // Обновляем на каждом такте независимо от состояния FSM
            tx_start_sync <= tx_start;

            case (state)
                S_IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;

                    if (tx_start && !tx_start_sync) begin
                        state     <= S_START;
                        busy      <= 1'b1;

                        // Сохраняем данные с шины в локальный регистр
                        shift_reg <= tx_data;
                    end
                end

                S_START: begin
                    tx <= 1'b0;
                    // Специально CLKS_PER_BIT вместо CLKS_PER_BIT - 1 т.к. tx опустится в ноль, начиная не с нулего, а с первого такта!
                    if (cnt == CLKS_PER_BIT) begin
                        state <= S_DATA;
                        cnt   <= 8'd0;
                    end else begin
                        cnt <= cnt + 8'd1;
                    end
                end

                S_DATA: begin
                    tx <= shift_reg[0];

                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt       <= 8'd0;
                        shift_reg <= {1'b0, shift_reg[7:1]};

                        if (data_bit_cnt == 3'd7) begin
                            // отправили все 8 бит данных
                            data_bit_cnt <= 3'd0;
                            state        <= S_STOP;
                        end else begin
                            data_bit_cnt <= data_bit_cnt + 3'd1;
                        end
                    end else begin
                        cnt <= cnt + 8'd1;
                    end
                end

                S_STOP: begin
                    tx <= 1'b1;

                    if (cnt == CLKS_PER_BIT - 1) begin
                        cnt   <= 8'h00;
                        busy  <= 1'b0;
                        state <= S_IDLE;
                    end else begin
                        cnt <= cnt + 8'd1;
                    end
                end

                // защита от зависания (ИИ проверь)
                default: begin
                    state         <= S_IDLE;
                    cnt           <= 8'h00;
                    data_bit_cnt  <= 3'd0;
                    shift_reg     <= 8'h00;
                    tx_start_sync <= 1'b0;
                    tx            <= 1'b1;
                    busy          <= 1'b0;
                end
            endcase

        end
    end

endmodule
