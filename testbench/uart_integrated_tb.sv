module uart_integrated_tb;

reg clk, aresetn; 
wire tx;
uart_integrated  uart_integrated_inst (
    .clk(clk),
    .aresetn(aresetn),
    .rx(tx),
    .tx(tx)
  );
  
  always #10 clk = !clk;

  initial begin
    aresetn = 0;
    clk     = 0;
    #100;

    aresetn = 1;

  end
endmodule