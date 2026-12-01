
`timescale 1ns / 1ps

module auto_baud_detector (
    input  clk,
    input  rst,
    input  rx,
    input  auto_baud_en,

    output reg [12:0] baud_div,
    output reg        baud_locked
);

    // --------------------------------------------------
    // RX synchronizer
    // --------------------------------------------------
    reg rx_sync1;
    reg rx_sync2;
    reg rx_sync2_d;

    wire falling_edge;

    assign falling_edge = rx_sync2_d & ~rx_sync2;

    // --------------------------------------------------
    // Measurement registers
    // --------------------------------------------------
    reg [31:0] cycle_counter;
    reg [31:0] total_interval;
    reg [2:0]  edge_count;

    // --------------------------------------------------
    // Synchronize RX to FPGA clock
    // --------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            rx_sync1   <= 1'b1;
            rx_sync2   <= 1'b1;
            rx_sync2_d <= 1'b1;
        end
        else begin
            rx_sync1   <= rx;
            rx_sync2   <= rx_sync1;
            rx_sync2_d <= rx_sync2;
        end
    end

    // --------------------------------------------------
    // Auto baud measurement
    // --------------------------------------------------
    always @(posedge clk) begin

        if (rst) begin
            cycle_counter <= 32'd0;
            total_interval <= 32'd0;
            edge_count <= 3'd0;

            // Default for 100 MHz clock and 115200 baud
            baud_div <= 13'd54;
            baud_locked <= 1'b0;
        end

        else if (!auto_baud_en) begin
            cycle_counter <= 32'd0;
            total_interval <= 32'd0;
            edge_count <= 3'd0;
            baud_locked <= 1'b0;
        end

        else if (!baud_locked) begin

            cycle_counter <= cycle_counter + 1'b1;

            // Detect falling edge
            if (falling_edge) begin

                // First falling edge
                if (edge_count == 3'd0) begin
                    edge_count <= 3'd1;
                    cycle_counter <= 32'd0;
                end

                // Subsequent falling edges
                else begin

                    // Measure first 3 intervals
                    if (edge_count < 3'd4) begin

                        total_interval <=
                            total_interval +
                            cycle_counter + 1'b1;

                        edge_count <= edge_count + 1'b1;
                        cycle_counter <= 32'd0;
                    end

                    // Fourth interval measured
                    else begin

                        // Four intervals are approximately
                        // 8 UART bit periods.
                        //
                        // baud_div = total_interval / 128
                        //
                        // +64 provides rounding before
                        // division by 128.

                        baud_div <=
                            (total_interval +
                             cycle_counter +
                             32'd1 +
                             32'd64) >> 7;

                        baud_locked <= 1'b1;
                        cycle_counter <= 32'd0;
                    end
                end
            end
        end
    end

endmodule
