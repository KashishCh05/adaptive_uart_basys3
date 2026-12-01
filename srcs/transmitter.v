
`timescale 1ns / 1ps

module transmitter (
    input        clk,
    input        clk_enb,
    input        wr_enb,
    input        rst,
    input  [7:0] data_in,

    output reg   tx,
    output       busy
);

    // --------------------------------------------------
    // State Encoding
    // --------------------------------------------------
    parameter idle_state  = 2'b00;
    parameter start_state = 2'b01;
    parameter data_state  = 2'b10;
    parameter stop_state  = 2'b11;

    // --------------------------------------------------
    // Internal Registers
    // --------------------------------------------------
    reg [7:0] data;
    reg [2:0] index;
    reg [1:0] state;

    // --------------------------------------------------
    // UART Transmitter
    // --------------------------------------------------
    always @(posedge clk) begin

        if (rst) begin
            state <= idle_state;
            tx    <= 1'b1;
            data  <= 8'b0;
            index <= 3'b0;
        end

        else begin

            case (state)

                // --------------------------------------------------
                // IDLE
                // --------------------------------------------------
                idle_state: begin

                    tx <= 1'b1;

                    if (wr_enb) begin
                        state <= start_state;
                        data  <= data_in;
                        index <= 3'b0;
                    end

                    else begin
                        state <= idle_state;
                    end

                end


                // --------------------------------------------------
                // START BIT
                // --------------------------------------------------
                start_state: begin

                    if (clk_enb) begin
                        tx    <= 1'b0;
                        state <= data_state;
                    end

                end


                // --------------------------------------------------
                // DATA BITS
                // --------------------------------------------------
                data_state: begin

                    if (clk_enb) begin

                        tx <= data[index];

                        if (index == 3'd7) begin
                            state <= stop_state;
                        end

                        else begin
                            index <= index + 1'b1;
                        end

                    end

                end


                // --------------------------------------------------
                // STOP BIT
                // --------------------------------------------------
                stop_state: begin

                    if (clk_enb) begin
                        tx    <= 1'b1;
                        state <= idle_state;
                    end

                end


                // --------------------------------------------------
                // DEFAULT
                // --------------------------------------------------
                default: begin

                    state <= idle_state;
                    tx    <= 1'b1;
                    data  <= 8'b0;
                    index <= 3'b0;

                end

            endcase

        end

    end

    // --------------------------------------------------
    // BUSY signal
    // HIGH whenever transmitter is not idle
    // --------------------------------------------------
    assign busy = (state != idle_state);

endmodule
