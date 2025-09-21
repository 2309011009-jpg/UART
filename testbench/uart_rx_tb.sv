module uart_rx_tb;

  // Parameters

  //Ports
  reg clk;
  reg aresetn;
  wire rx;
  wire tx;
  reg rx_tick;
  reg tx_tick;
  wire [7:0] rx_data;
  reg [7:0] tx_data;
  reg [1:0] stop_bit_width;
  reg en;
  wire rx_done;
  wire tx_baud_gen_en;
  wire rx_baud_gen_en;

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

reg[3:0] cnt = 0;
always begin
  if (tx_baud_gen_en && cnt == '1) begin
    tx_tick = 1;
  end
  if (rx_baud_gen_en) begin
    cnt = cnt + 1;
    rx_tick = 1;
  end
  #10;
    rx_tick = 0;
    tx_tick = 0;

  #90;

end

initial begin
  clk = 0;
  aresetn = 0;
  
  stop_bit_width = 2'b01;
  en = 0;
  tx_data = 8'h00;
  tx_tick = 0;

  #200;
  aresetn = 1;
  tx_data = 8'h5A;

  #100;
  en = 1;
end

endmodule