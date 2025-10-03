//! This module gives "ticks" to uart_rx and uart_tx with frequency depending
//! on the software programmable clock_per_bit.

module uart_baud_gen (
    input  logic        clk,
    input  logic        aresetn,

    input  logic [31:0] clock_per_bit,

    input  logic        half_bit_tick,
    input  logic        tx_en,
    input  logic        rx_en,

    output logic        tx_tick,
    output logic        rx_tick
  );

  logic [31:0] tx_baud;
  logic [31:0] rx_baud;

  assign tx_tick = (tx_baud == clock_per_bit - 1) 
      || (half_bit_tick && tx_baud == clock_per_bit / 2);
      
  assign rx_tick = (rx_en && rx_baud == (clock_per_bit / 16) - 1);

  always_ff @(posedge clk or negedge aresetn) begin : Rx_Baud_Generator
    if (!aresetn) rx_baud <= 0;
    else if (rx_en) begin
      if (rx_tick) rx_baud <= 0;
      else rx_baud <= rx_baud + 1;
    end
    
  end

always_ff @(posedge clk or negedge aresetn) begin : Tx_Baud_Generator
    if (!aresetn) tx_baud <= 0;
    else if (tx_en) begin
      if (tx_tick) tx_baud <= 0;
      else tx_baud <= tx_baud + 1;
    end

  end

endmodule
