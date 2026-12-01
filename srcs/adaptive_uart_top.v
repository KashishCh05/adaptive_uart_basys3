
`timescale 1ns / 1ps

module adaptive_uart_top (
    input         clk,
    input         rst,
    input         rx,

    output        tx,

    output [15:0] led,
    output [7:0]  seg,
    output [3:0]  an
);

    // ==================================================
    // AUTO-BAUD SIGNALS
    // ==================================================

    wire [12:0] baud_div;
    wire        baud_locked;

    wire        rx_enb;
    wire        tx_enb;


    // ==================================================
    // UART RX SIGNALS
    // ==================================================

    wire [7:0] data_out;
    wire       rdy;


    // ==================================================
    // UART TX SIGNALS
    // ==================================================

    wire       tx_busy;


    // ==================================================
    // WAIT FOR RX TO RETURN HIGH AFTER TRAINING BYTE
    // ==================================================

    reg uart_enable;

    always @(posedge clk) begin

        if (rst) begin
            uart_enable <= 1'b0;
        end

        else if (!baud_locked) begin
            uart_enable <= 1'b0;
        end

        else if (!uart_enable && rx) begin
            uart_enable <= 1'b1;
        end

    end


    // ==================================================
    // UART RESET
    //
    // Receiver and transmitter remain reset until:
    //
    // 1. Baud rate has been detected
    // 2. RX has returned HIGH
    //
    // ==================================================

    wire uart_rst;

    assign uart_rst = rst | ~uart_enable;


    // ==================================================
    // AUTO-BAUD DETECTOR
    // ==================================================

    auto_baud_detector abd (
        .clk          (clk),
        .rst          (rst),
        .rx           (rx),
        .auto_baud_en (1'b1),

        .baud_div     (baud_div),
        .baud_locked  (baud_locked)
    );


    // ==================================================
    // ADAPTIVE BAUD RATE GENERATOR
    // ==================================================

    adaptive_baud_rate_generator abr (
        .clk         (clk),
        .rst         (rst),

        .baud_locked (baud_locked),
        .baud_div    (baud_div),

        .tx_enb      (tx_enb),
        .rx_enb      (rx_enb)
    );


    // ==================================================
    // UART RECEIVER
    // ==================================================

    uart_receiver ur (
        .clk      (clk),
        .rst      (uart_rst),
        .rx       (rx),

        .rdy_clr  (rdy && !tx_busy),
        .clk_en   (rx_enb),

        .data_out (data_out),
        .rdy      (rdy)
    );


    // ==================================================
    // UART TRANSMITTER
    // ==================================================

    transmitter ut (
        .clk     (clk),
        .clk_enb (tx_enb),

        .wr_enb  (rdy && !tx_busy),

        .rst     (uart_rst),

        .data_in (data_out),

        .tx      (tx),
        .busy    (tx_busy)
    );


    // ==================================================
    // LEDs
    // ==================================================

    // Display received/transmitted byte on LED[7:0]
    assign led[7:0] = data_out;

    // Unused LEDs
    assign led[14:8] = 7'b0;

    // LED15 = baud locked indicator
    assign led[15] = baud_locked;


    // ==================================================
    // 7-SEGMENT DISPLAY
    // ==================================================

    seg_7_display display (
        .clk  (clk),
        .rst  (rst),
        .data (data_out),
        .seg  (seg),
        .an   (an)
    );

endmodule