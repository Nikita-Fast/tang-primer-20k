`timescale 1ns / 1ps

module tb_uart_tx;

    localparam BIT_PERIOD = 8680;

    reg        clk;
    reg        rst_n;
    reg  [7:0] tx_data;
    reg        tx_start;
    wire       tx;
    wire       busy;

    wire [7:0] rx_data;
    wire       rx_valid;

    uart_tx dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .tx_data (tx_data),
        .tx_start(tx_start),
        .tx      (tx),
        .busy    (busy)
    );

    uart_rx u_uart_rx (
        .clk     (clk),
        .rst_n   (rst_n),
        .rx      (tx),
        .rx_data (rx_data),
        .rx_valid(rx_valid)
    );

    initial begin
        clk = 0;
        forever #18.5 clk = ~clk;
    end

    // Задача для отправки байта и автоматической сверки через uart_rx
    task send_byte;
        input [7:0] data_in;
        begin
            // Ждём освобождения передатчика
            wait (!busy);
            @(posedge clk);

            // Выставляем данные и строб запуска
            tx_data  <= data_in;
            tx_start <= 1'b1;
            @(posedge clk);
            tx_start <= 1'b0;

            // Ждём подтверждения приёма от uart_rx
            @(posedge rx_valid);
            @(posedge clk);

            if (rx_data === data_in) begin
                $display("[PASS] Отправлено: 0x%h ('%c') -> Принято: 0x%h",
                         data_in, data_in, rx_data);
            end else begin
                $display("[FAIL] ОШИБКА! Отправлено: 0x%h -> Принято: 0x%h",
                         data_in, rx_data);
            end
        end
    endtask

    // Основной сценарий теста
    initial begin
        $dumpfile("tb_uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);

        // Начальный сброс
        rst_n    = 1'b0;
        tx_data  = 8'h00;
        tx_start = 1'b0;
        repeat (10) @(posedge clk);
        rst_n = 1'b1;
        repeat (10) @(posedge clk);

        $display("=== Старт симуляции UART TX ===");

        // 1. Проверка граничных и чередующихся паттернов
        send_byte(8'h55);  // 01010101
        send_byte(8'hAA);  // 10101010
        send_byte(8'h00);  // Все нули
        send_byte(8'hFF);  // Все единицы

        // 2. Передача текста подряд (проверка работы без пауз между байтами)
        send_byte("O");
        send_byte("K");
        send_byte("!");

        // 3. Проверка защиты от повторного старта, пока tx_start зажат в '1'
        wait (!busy);
        @(posedge clk);
        tx_data  <= 8'h3C;
        tx_start <= 1'b1;  // Держим tx_start в единице всю передачу
        @(posedge rx_valid);
        @(posedge clk);
        tx_start <= 1'b0;
        repeat (BIT_PERIOD * 2)
        #1; // Ждём 2 битовых интервала, убеждаемся что второй раз не отправилось

        if (busy === 1'b0) begin
            $display(
                "[PASS] Защита от удержания tx_start сработала корректно.");
        end else begin
            $display(
                "[FAIL] Передатчик запустился повторно при удержании tx_start!");
        end

        $display("=== Симуляция завершена ===");
        $finish;
    end

    // Защита от бесконечного зависания, если rx_valid так и не придёт
    initial begin
        #(BIT_PERIOD * 150);
        $display(
            "[TIMEOUT] Симуляция прервана по таймауту (нет ответа от uart_rx)!");
        $finish;
    end


endmodule
