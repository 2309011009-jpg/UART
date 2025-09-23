
module uart_baud_gen_tb;

  // Parameters

  //Ports
  wire tx;
  reg [7:0] tx_data;
  reg [1:0] stop_bit_width;
  reg en;
  wire tx_baud_gen_en;
  wire rx_baud_gen_en;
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
    .tx_en(tx_baud_gen_en),
    .rx_en(rx_baud_gen_en),
    .tx_tick(tx_tick),
    .rx_tick(rx_tick)
  );



  uart_rx  uart_rx_inst (
    .clk(clk),
    .aresetn(aresetn),
    .rx(tx),
    .tick(rx_tick),
    .data(rx_data),
    .rx_done(rx_done),
    .baud_gen_en(rx_baud_gen_en)
  );

  uart_tx  uart_tx_inst (
    .clk(clk),
    .aresetn(aresetn),
    .stop_bit_width(stop_bit_width),
    .en(en),
    .data(tx_data),
    .tick(tx_tick),
    .half_bit_tick(half_bit_tick),
    .baud_gen_en(tx_baud_gen_en),
    .tx_done(tx_done),
    .tx(tx)
  );



always #5  clk = ! clk ;

initial begin
  clk = 0;
  aresetn = 0;
  stop_bit_width = 2'b01;
  en = 0;
  tx_data = 8'h5A;

  #200;
  aresetn = 1;

  #100;
  tx_en = 1;
  rx_en = 1;
  half_bit_tick = 0;

  clock_per_bit = 32;

  #100;
  en = 1;

end
endmodule