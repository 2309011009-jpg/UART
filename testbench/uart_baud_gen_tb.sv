
module uart_baud_gen_tb;

  // Parameters

  //Ports
  reg clk;
  reg aresetn;
  reg [31:0] clock_per_bit;
  reg half_bit_tick;
  reg tx_en;
  reg rx_en;
  wire tx_tick;
  wire rx_tick;

  uart_baud_gen  uart_baud_gen_inst (
    .clk(clk),
    .aresetn(aresetn),
    .clock_per_bit(clock_per_bit),
    .half_bit_tick(half_bit_tick),
    .tx_en(tx_en),
    .rx_en(rx_en),
    .tx_tick(tx_tick),
    .rx_tick(rx_tick)
  );

always #5  clk = ! clk ;

initial begin
  clk = 0;
  aresetn = 0;

  #200;
  aresetn = 1;

  #100;
  tx_en = 1;
  rx_en = 1;
  half_bit_tick = 1;

  clock_per_bit = 16;


end
endmodule