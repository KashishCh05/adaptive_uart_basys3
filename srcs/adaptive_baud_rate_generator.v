module adaptive_baud_rate_generator ( 
    input        clk, 
    input        rst, 
 
    input        baud_locked, 
    input [12:0] baud_div, 
 
    output reg   tx_enb, 
    output reg   rx_enb 
); 
 
    // RX counter: generates 16x baud sampling enable 
    reg [12:0] rx_counter; 
 
    // TX counter: generates 1x baud enable 
    // Maximum baud_div is about 5208. 
    // TX period = 5208 x 16 = 83328 clocks. 
    // 17 bits are required. 
    reg [16:0] tx_counter; 
 
    // -------------------------------------------------- 
    // Baud generators 
    // -------------------------------------------------- 
    always @(posedge clk) begin 
 
        if (rst) begin 
            rx_counter <= 13'd0; 
            tx_counter <= 17'd0; 
 
            rx_enb <= 1'b0; 
            tx_enb <= 1'b0; 
        end 
 
        else if (!baud_locked) begin 
            rx_counter <= 13'd0; 
            tx_counter <= 17'd0; 
 
            rx_enb <= 1'b0; 
            tx_enb <= 1'b0; 
        end 
 
        else begin 
 
            // ------------------------------------------ 
            // RX: 16x baud rate 
            // ------------------------------------------ 
            if (rx_counter >= baud_div - 1'b1) begin 
                rx_counter <= 13'd0; 
                rx_enb <= 1'b1; 
            end 
            else begin 
                rx_counter <= rx_counter + 1'b1; 
                rx_enb <= 1'b0; 
            end 
 
 
            // ------------------------------------------ 
            // TX: 1x baud rate 
            // 
            // One TX enable every 16 RX periods 
            // ------------------------------------------ 
           if (tx_counter >= ({4'b0000, baud_div} << 4) - 1'b1)begin 
                tx_counter <= 17'd0; 
                tx_enb <= 1'b1; 
            end 
            else begin 
                tx_counter <= tx_counter + 1'b1; 
                tx_enb <= 1'b0; 
            end 
 
        end 
    end 
 
endmodule