// File: tb_full_system.v
// PHIEN BAN DA SUA: Hoan toan tuong thich voi Verilog-2001.
// Da loai bo cu phap SystemVerilog (fork...join).
`timescale 1ns / 1ps

module tb_full_system;

    // --- Thong so mo phong ---
    localparam CLKS_PER_BIT = 10;
    localparam CLK_PERIOD   = 10;

    // --- Tin hieu ---
    reg clk;
    reg reset;
    
    // Tin hieu cho ben gui
    reg        start_transmission;
    reg [3:0]  data_to_send;
    wire [7:0] encoded_codeword;
    wire       tx_serial_out;
    wire       tx_is_busy;
    
    // Tin hieu cho kenh truyen (de tao loi)
    reg        rx_serial_in;

    // Tin hieu cho ben nhan
    wire       data_is_valid;
    wire [7:0] received_codeword;
    wire [3:0] final_data_out;
    wire       single_err_flag;
    wire       double_err_flag;

    // --- Khoi tao cac Module ---
    hamming_encoder encoder (
        .data_in(data_to_send),
        .codeword_out(encoded_codeword)
    );

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uart_transmitter (
        .clk(clk),
        .reset(reset),
        .tx_start(start_transmission),
        .data_in(encoded_codeword),
        .tx_serial(tx_serial_out),
        .tx_busy(tx_is_busy)
    );

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uart_receiver (
        .clk(clk),
        .reset(reset),
        .rx_serial(rx_serial_in),
        .data_out(received_codeword),
        .rx_valid(data_is_valid)
    );

    hamming_decoder decoder (
        .codeword_in(received_codeword),
        .data_out(final_data_out),
        .single_error(single_err_flag),
        .double_error(double_err_flag)
    );

    // --- Tao Clock ---
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    // --- Mo phong kenh truyen ---
    // Mac dinh, kenh truyen hoan hao (khong nhieu)
    always @(*) begin
        rx_serial_in = tx_serial_out;
    end

    // --- Kich ban Test ---
    initial begin
        // Khoi tao
        reset = 1;
        start_transmission = 0;
        data_to_send = 4'b0000;
        # (CLK_PERIOD * 2);
        reset = 0;
        # (CLK_PERIOD * 10);
        
        $display("--- BAT DAU MO PHONG (CHUAN VERILOG) ---");

        // === CASE 1: KHONG CO LOI ===
        $display("\n[CASE 1: KHONG CO LOI]");
        data_to_send = 4'b1011;
        start_transmission = 1;
        #CLK_PERIOD;
        start_transmission = 0;
        
        wait (data_is_valid);
        #1;
        $display("Data goc       : %b", data_to_send);
        $display("Data nhan duoc : %b", final_data_out);
        $display("Co loi         : single=%b, double=%b", single_err_flag, double_err_flag);
        if(final_data_out === data_to_send && !single_err_flag && !double_err_flag)
            $display("--> KET QUA: DUNG");
        else
            $display("--> KET QUA: SAI");

        # (CLK_PERIOD * 20);

        // === CASE 2: LOI 1 BIT ===
        $display("\n[CASE 2: LOI 1 BIT]");
        data_to_send = 4'b0101;
        start_transmission = 1;
        #CLK_PERIOD;
        start_transmission = 0;
        
        // Doi den thoi diem can tao loi va lat bit
        // Thoi diem: giua bit D5 (bit thu 5 duoc truyen)
        # (CLK_PERIOD * CLKS_PER_BIT * 5.5);
        $display("@%0t: Injecting 1-bit error.", $time);
        rx_serial_in <= ~tx_serial_out; // Tao loi
        #CLK_PERIOD; // Giu loi trong 1 clock, sau do 'always' block se sua lai rx_serial_in
        
        wait(data_is_valid);
        #1;
        $display("Data goc       : %b", data_to_send);
        $display("Data nhan duoc : %b", final_data_out);
        $display("Co loi         : single=%b, double=%b", single_err_flag, double_err_flag);
        if(final_data_out === data_to_send && single_err_flag && !double_err_flag)
            $display("--> KET QUA: DUNG (Sua loi thanh cong)");
        else
            $display("--> KET QUA: SAI");

        # (CLK_PERIOD * 20);

        // === CASE 3: LOI 2 BIT ===
        $display("\n[CASE 3: LOI 2 BIT]");
        data_to_send = 4'b1100;
        start_transmission = 1;
        #CLK_PERIOD;
        start_transmission = 0;

        // Tao 2 loi bang cach cho tuan tu
        // Loi 1 tai P2 (bit thu 2)
        # (CLK_PERIOD * CLKS_PER_BIT * 2.5);
        $display("@%0t: Injecting 2-bit error #1.", $time);
        rx_serial_in <= ~tx_serial_out; // Tao loi 1
        #CLK_PERIOD;

        // Cho them mot khoang nua de den vi tri loi thu 2
        // Thoi gian da troi qua: 2.5 bit. Vi tri loi 2 la 6.5 bit.
        // Can cho them: 6.5 - 2.5 = 4.0 bit
        # (CLK_PERIOD * CLKS_PER_BIT * 4.0);
        $display("@%0t: Injecting 2-bit error #2.", $time);
        rx_serial_in <= ~tx_serial_out; // Tao loi 2
        #CLK_PERIOD;
        
        wait(data_is_valid);
        #1;
        $display("Data goc       : %b", data_to_send);
        $display("Data nhan duoc : %b (se sai)", final_data_out);
        $display("Co loi         : single=%b, double=%b", single_err_flag, double_err_flag);
        if(final_data_out !== data_to_send && !single_err_flag && double_err_flag)
            $display("--> KET QUA: DUNG (Phat hien loi kep thanh cong)");
        else
            $display("--> KET QUA: SAI");

        # (CLK_PERIOD * 20);
        $finish;
    end

endmodule