
`timescale 1ns / 1ps

module seg_7_display (
    input        clk,
    input        rst,
    input  [7:0] data,

    output reg [7:0] seg,
    output reg [3:0] an
);

    reg [16:0] refresh_counter;
    reg        digit_select;
    reg [3:0]  digit;

    // -------------------------------------------------
    // Display refresh counter
    // -------------------------------------------------
    always @(posedge clk) begin

        if (rst) begin
            refresh_counter <= 17'd0;
            digit_select    <= 1'b0;
        end

        else begin

            if (refresh_counter == 17'd99999) begin
                refresh_counter <= 17'd0;
                digit_select    <= ~digit_select;
            end

            else begin
                refresh_counter <= refresh_counter + 1'b1;
            end

        end

    end


    // -------------------------------------------------
    // Select which digit to display
    // -------------------------------------------------
    always @(*) begin

        if (digit_select == 1'b0) begin

            // Right digit = lower nibble
            digit = data[3:0];

            // Active-low digit enable
            an = 4'b1110;

        end

        else begin

            // Next digit = upper nibble
            digit = data[7:4];

            // Active-low digit enable
            an = 4'b1101;

        end

    end


    // -------------------------------------------------
    // Hexadecimal to 7-segment decoder
    // -------------------------------------------------
    always @(*) begin

        case (digit)

            4'h0: seg = 8'b1100_0000;
            4'h1: seg = 8'b1111_1001;
            4'h2: seg = 8'b1010_0100;
            4'h3: seg = 8'b1011_0000;
            4'h4: seg = 8'b1001_1001;
            4'h5: seg = 8'b1001_0010;
            4'h6: seg = 8'b1000_0010;
            4'h7: seg = 8'b1111_1000;
            4'h8: seg = 8'b1000_0000;
            4'h9: seg = 8'b1001_0000;
            4'hA: seg = 8'b1000_1000;
            4'hB: seg = 8'b1000_0011;
            4'hC: seg = 8'b1100_0110;
            4'hD: seg = 8'b1010_0001;
            4'hE: seg = 8'b1000_0110;
            4'hF: seg = 8'b1000_1110;

            default: seg = 8'b1111_1111;

        endcase

    end

endmodule
