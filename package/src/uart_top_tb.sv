`include "/home/kaansamet/RTLProjects/UART/defines/uart_addresses.svh"
module uart_top_tb;

  //Ports
  reg  S_AXI_ACLK;
  reg  S_AXI_ARESETN;
  reg  S_AXI_AWVALID;
  wire  S_AXI_AWREADY;
  reg [4:0] S_AXI_AWADDR;
  reg [2:0] S_AXI_AWPROT;
  reg  S_AXI_WVALID;
  wire  S_AXI_WREADY;
  reg [31:0] S_AXI_WDATA;
  reg [3:0] S_AXI_WSTRB;
  wire  S_AXI_BVALID;
  reg  S_AXI_BREADY;
  wire	[1:0] S_AXI_BRESP;
  reg  S_AXI_ARVALID;
  wire  S_AXI_ARREADY;
  reg [4:0] S_AXI_ARADDR;
  reg [2:0] S_AXI_ARPROT;
  wire  S_AXI_RVALID;
  reg  S_AXI_RREADY;
  wire	[31:0] S_AXI_RDATA;
  wire	[1:0] S_AXI_RRESP;

  wire  tx_rx;




  uart_top  uart_top_inst (
    .S_AXI_ACLK(S_AXI_ACLK),
    .S_AXI_ARESETN(S_AXI_ARESETN),
    .S_AXI_AWVALID(S_AXI_AWVALID),
    .S_AXI_AWREADY(S_AXI_AWREADY),
    .S_AXI_AWADDR(S_AXI_AWADDR),
    .S_AXI_AWPROT(S_AXI_AWPROT),
    .S_AXI_WVALID(S_AXI_WVALID),
    .S_AXI_WREADY(S_AXI_WREADY),
    .S_AXI_WDATA(S_AXI_WDATA),
    .S_AXI_WSTRB(S_AXI_WSTRB),
    .S_AXI_BVALID(S_AXI_BVALID),
    .S_AXI_BREADY(S_AXI_BREADY),
    .S_AXI_BRESP(S_AXI_BRESP),
    .S_AXI_ARVALID(S_AXI_ARVALID),
    .S_AXI_ARREADY(S_AXI_ARREADY),
    .S_AXI_ARADDR(S_AXI_ARADDR),
    .S_AXI_ARPROT(S_AXI_ARPROT),
    .S_AXI_RVALID(S_AXI_RVALID),
    .S_AXI_RREADY(S_AXI_RREADY),
    .S_AXI_RDATA(S_AXI_RDATA),
    .S_AXI_RRESP(S_AXI_RRESP),
    .rx(tx_rx),
    .tx(tx_rx)
  );

always #5  S_AXI_ACLK = ! S_AXI_ACLK ;


task automatic axi_write (
    input  [4:0] addr,
    input  [31:0] data
);
begin
    // drive address and data together
    S_AXI_AWADDR  <= addr;
    S_AXI_AWPROT  <= 3'b000;
    S_AXI_AWVALID <= 1;

    S_AXI_WDATA   <= data;
    S_AXI_WSTRB   <= 4'hF;
    S_AXI_WVALID  <= 1;

    // wait for both to complete
    do @(posedge S_AXI_ACLK); while (!S_AXI_AWREADY || !S_AXI_WREADY);

    S_AXI_AWVALID <= 0;
    S_AXI_WVALID  <= 0;

    // response
    S_AXI_BREADY <= 1;
    do @(posedge S_AXI_ACLK); while (!S_AXI_BVALID);
    S_AXI_BREADY <= 0;
end
endtask


task automatic axi_read (
    input  [4:0] addr
);
begin
    // Address channel
    S_AXI_ARADDR  <= addr;
    S_AXI_ARPROT  <= 3'b000; // default
    S_AXI_ARVALID <= 1;
    @(posedge S_AXI_ACLK);
    while (!S_AXI_ARREADY) @(posedge S_AXI_ACLK);
    S_AXI_ARVALID <= 0;
end
endtask


initial begin
  // Initialize AXI Ports
  S_AXI_ACLK = 0;
  S_AXI_ARESETN = 0;
  S_AXI_AWVALID = 0;
  S_AXI_AWADDR = 0;
  S_AXI_AWPROT = 0;
  S_AXI_WVALID = 0;
  S_AXI_WDATA = 0;
  S_AXI_WSTRB = 0;
  S_AXI_BREADY = 0;
  S_AXI_ARVALID = 0;
  S_AXI_ARADDR = 0;
  S_AXI_ARPROT = 0;
  S_AXI_RREADY = 0;

  #100;
  S_AXI_ARESETN = 1;
  
  #100;

  axi_write(`UART_CPB_ADDR, 32'd48);
  axi_write(`UART_STP_ADDR, 32'b01);
  axi_write(`UART_TDR_ADDR, 32'h5A);
  axi_write(`UART_CFG_ADDR, 32'b001);
  repeat ((11 * 16) - 3) @(posedge S_AXI_ACLK);
  axi_write(`UART_CFG_ADDR, 32'b000);
  




end

endmodule