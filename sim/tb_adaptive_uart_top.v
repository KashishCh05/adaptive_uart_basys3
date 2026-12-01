`timescale 1ns / 1ps

module tb_adaptive_uart_top;

    reg clk;
    reg rst;
    reg rx;

    wire tx;

    wire [15:0] led;
    wire [7:0]  seg;
    wire [3:0]  an;


    // ==================================================
    // DUT
    // ==================================================

    adaptive_uart_top dut (
        .clk (clk),
        .rst (rst),
        .rx  (rx),

        .tx  (tx),

        .led (led),
        .seg (seg),
        .an  (an)
    );


    // ==================================================
    // 100 MHz FPGA CLOCK
    // 10 ns period
    // ==================================================

    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


    // ==================================================
    // UART BIT TIME
    // 115200 baud
    //
    // 1 / 115200 = 8.680555 us
    //              = 8680.555 ns
    //
    // Rounded to 8681 ns
    // ==================================================

    localparam integer BIT_TIME_NS = 8681;


    // ==================================================
    // SEND ONE UART BIT
    // ==================================================

    task send_bit;
        input bit_value;

        begin
            rx = bit_value;
            #(BIT_TIME_NS);
        end
    endtask


    // ==================================================
    // SEND ONE UART BYTE
    //
    // UART format:
    //
    // Start = 0
    // 8 data bits, LSB first
    // Stop = 1
    // ==================================================

    task send_uart_byte;
        input [7:0] data;

        integer i;

        begin

            // Start bit
            send_bit(1'b0);

            // Data bits
            for (i = 0; i < 8; i = i + 1)
                send_bit(data[i]);

            // Stop bit
            send_bit(1'b1);

        end
    endtask


    // ==================================================
    // MAIN TEST
    // ==================================================

    initial begin

        // ------------------------------------------------
        // Initial state
        // ------------------------------------------------

        rx  = 1'b1;
        rst = 1'b1;


        // ------------------------------------------------
        // Reset FPGA
        // ------------------------------------------------

        #100;

        rst = 1'b0;


        // ------------------------------------------------
        // Give circuit some time after reset
        // ------------------------------------------------

        #1000;


        // =================================================
        // STEP 1
        // SEND 0x55 TRAINING BYTE
        // =================================================

        $display("");
        $display("=======================================");
        $display(" Sending UART training byte: 0x55");
        $display("=======================================");

        send_uart_byte(8'h55);


        // ------------------------------------------------
        // Wait for auto-baud detector to lock
        // ------------------------------------------------

        #5000;


        $display("");
        $display("Auto-baud result:");
        $display("baud_locked = %b", dut.baud_locked);
        $display("baud_div    = %d", dut.baud_div);


        // =================================================
        // STEP 2
        // SEND ACTUAL DATA
        // =================================================

        $display("");
        $display("=======================================");
        $display(" Sending actual data: 0x41 ('A')");
        $display("=======================================");

        send_uart_byte(8'h41);


        // ------------------------------------------------
        // Wait for RX and TX to finish
        // ------------------------------------------------

        #20000;


        // =================================================
        // FINAL RESULTS
        // =================================================

        $display("");
        $display("=======================================");
        $display(" FINAL RESULTS");
        $display("=======================================");

        $display("baud_locked = %b", dut.baud_locked);
        $display("baud_div    = %d", dut.baud_div);
        $display("RX data     = %h", dut.data_out);
        $display("TX busy     = %b", dut.tx_busy);
        $display("LED         = %h", led);

        $display("=======================================");


        #1000;

        $finish;

    end

endmodule