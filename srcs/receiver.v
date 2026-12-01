
`timescale 1ns / 1ps

module uart_receiver (
    input        clk,
    input        rst,
    input        rx,
    input        rdy_clr,
    input        clk_en,

    output reg [7:0] data_out,
    output reg       rdy
);

    // --------------------------------------------------
    // State definitions
    // --------------------------------------------------
    parameter start_state    = 2'b00;
    parameter data_out_state = 2'b01;
    parameter stop_state     = 2'b10;

    // --------------------------------------------------
    // Internal registers
    // --------------------------------------------------
    reg [1:0] state;
    reg [3:0] sample;
    reg [3:0] index;
    reg [7:0] temp_register;

    // --------------------------------------------------
    // UART Receiver
    // --------------------------------------------------
    always @(posedge clk) begin

        if (rst) begin
            state         <= start_state;
            sample        <= 4'd0;
            index         <= 4'd0;
            temp_register <= 8'b0;
            data_out      <= 8'b0;
            rdy           <= 1'b0;
        end

        else begin

            // --------------------------------------------------
            // Clear ready flag
            // --------------------------------------------------
            if (rdy_clr)
                rdy <= 1'b0;

            // --------------------------------------------------
            // UART sampling enable
            // clk_en = 16x baud enable
            // --------------------------------------------------
            if (clk_en) begin

                case (state)

                    // --------------------------------------------------
                    // START BIT
                    // --------------------------------------------------
                    start_state: begin

                        if (rx == 1'b0)
                            sample <= sample + 1'b1;
                        else
                            sample <= 4'd0;

                        // Start bit detected
                        if (sample == 4'd15) begin

                            state         <= data_out_state;
                            sample        <= 4'd0;
                            index         <= 4'd0;
                            temp_register <= 8'b0;

                        end

                    end


                    // --------------------------------------------------
                    // DATA BITS
                    // --------------------------------------------------
                    data_out_state: begin

                        sample <= sample + 1'b1;

                        // Sample in the middle of the UART bit
                        if (sample == 4'd8) begin
                            temp_register[index] <= rx;
                        end

                        // End of one UART bit
                        if (sample == 4'd15) begin

                            sample <= 4'd0;

                            // All 8 data bits received
                            if (index == 4'd7) begin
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

                        sample <= sample + 1'b1;

                        // Stop bit period completed
                        if (sample == 4'd15) begin

                            state    <= start_state;
                            data_out <= temp_register;
                            rdy      <= 1'b1;
                            sample   <= 4'd0;

                        end

                    end


                    // --------------------------------------------------
                    // DEFAULT
                    // --------------------------------------------------
                    default: begin

                        state  <= start_state;
                        sample <= 4'd0;
                        index  <= 4'd0;

                    end

                endcase

            end

        end

    end

endmodule
