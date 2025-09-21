module uart_tx_tb;

  // Parameters

  //Ports
  reg clk;
  reg aresetn;
  reg [1:0] stop_bit_width;
  reg en;
  reg [7:0] data;
  reg tx_tick;
  wire half_bit_tick;
  wire baud_gen_en;
  wire tx_done;
  wire tx;

  uart_tx  uart_tx_inst (
    .clk(clk),
    .aresetn(aresetn),
    .stop_bit_width(stop_bit_width),
    .en(en),
    .data(data),
    .tx_tick(tx_tick),
    .half_bit_tick(half_bit_tick),
    .baud_gen_en(baud_gen_en),
    .tx_done(tx_done),
    .tx(tx)
  );

always #5  clk = ! clk ;

always begin
  #50
  if (baud_gen_en) tx_tick = 1;
  #10;
  tx_tick = 0;
end

initial begin
  clk = 0;
  aresetn = 0;
  
  stop_bit_width = 2'b01;
  en = 0;
  data = 8'h00;
  tx_tick = 0;

  #200;
  aresetn = 1;
  data = 8'h5A;

  #100;
  en = 1;
end



endmodule