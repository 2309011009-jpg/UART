module uart_top(
		input	  wire					S_AXI_ACLK,
		input	  wire					S_AXI_ARESETN,
		//! @virtualbus AXI_Write_Address_Bus
		input 	wire					S_AXI_AWVALID,
		output	wire					S_AXI_AWREADY,
		input	  wire	[4:0]		S_AXI_AWADDR,
		input	  wire	[2:0]		S_AXI_AWPROT,
    //! @end
		//! @virtualbus AXI_Write_Data_Bus
		input	  wire					S_AXI_WVALID,
		output	wire					S_AXI_WREADY,
		input	  wire	[31:0]	S_AXI_WDATA,
		input	  wire	[3:0]	  S_AXI_WSTRB,
		//! @end
    //! @virtualbus AXI_Write_Response_Bus
		output	wire					S_AXI_BVALID,
		input	  wire					S_AXI_BREADY,
		output	wire	[1:0]		S_AXI_BRESP,
		//! @end
    //! @virtualbus AXI_Read_Address_Bus
		input	  wire					S_AXI_ARVALID,
		output	wire					S_AXI_ARREADY,
		input	  wire	[4:0]		S_AXI_ARADDR,
		input	  wire	[2:0]		S_AXI_ARPROT,
		//! @end
    //! @virtualbus AXI_Read_Data_Bus
		output	wire					S_AXI_RVALID,
		input	  wire					S_AXI_RREADY,
		output	wire	[31:0]	S_AXI_RDATA,
		output	wire	[1:0]		S_AXI_RRESP,
		//! @end

    input   wire rx,
    output  wire tx
);

wire [7:0] captured_data;
wire       data_received;
wire       transmit_complete;

wire tx_tick, rx_tick;
wire tx_en, rx_en;
wire half_bit_tick;

wire tx_idle, rx_idle;

wire [31:0] UART_CPB, UART_STP, UART_RDR, UART_TDR, UART_CFG;


uart_axi uart_axi_inst (
    .S_AXI_ACLK           (S_AXI_ACLK),
    .S_AXI_ARESETN        (S_AXI_ARESETN),
    .S_AXI_AWVALID        (S_AXI_AWVALID),
    .S_AXI_AWREADY        (S_AXI_AWREADY),
    .S_AXI_AWADDR         (S_AXI_AWADDR),
    .S_AXI_WVALID         (S_AXI_WVALID),
    .S_AXI_WREADY         (S_AXI_WREADY),
    .S_AXI_WDATA          (S_AXI_WDATA),
    .S_AXI_BVALID         (S_AXI_BVALID),
    .S_AXI_BREADY         (S_AXI_BREADY),
    .S_AXI_BRESP          (S_AXI_BRESP),
    .S_AXI_ARVALID        (S_AXI_ARVALID),
    .S_AXI_ARREADY        (S_AXI_ARREADY),
    .S_AXI_ARADDR         (S_AXI_ARADDR),
    .S_AXI_RVALID         (S_AXI_RVALID),
    .S_AXI_RREADY         (S_AXI_RREADY),
    .S_AXI_RDATA          (S_AXI_RDATA),
    .S_AXI_RRESP          (S_AXI_RRESP),
    .captured_data        (captured_data),
    .data_received        (data_received),
    .transmit_complete    (transmit_complete),
    .UART_CPB             (UART_CPB),
    .UART_STP             (UART_STP),
    .UART_RDR             (UART_RDR),
    .UART_TDR             (UART_TDR),
    .UART_CFG             (UART_CFG),
    .tx_idle              (tx_idle),
    .rx_idle              (rx_idle)
  );

uart_baud_gen  uart_baud_gen_inst (
    .clk              (S_AXI_ACLK),
    .aresetn          (S_AXI_ARESETN),
    .clock_per_bit    (UART_CPB),
    .half_bit_tick    (half_bit_tick),
    .tx_en            (tx_en),
    .rx_en            (rx_en),
    .tx_tick          (tx_tick),
    .rx_tick          (rx_tick)
  );


  uart_tx  uart_tx_inst (
    .clk              (S_AXI_ACLK),
    .aresetn          (S_AXI_ARESETN),
    .stop_bit_width   (UART_STP[1:0]),
    .en               (UART_CFG[0]),
    .data             (UART_TDR[7:0]),
    .tick             (tx_tick),
    .tx               (tx),
    .tx_done          (transmit_complete),
    .baud_gen_en      (tx_en),
    .half_bit_tick    (half_bit_tick),
    .idle             (tx_idle)
  );

  uart_rx  uart_rx_inst (
    .clk            (S_AXI_ACLK),
    .aresetn        (S_AXI_ARESETN),
    .rx             (rx),
    .tick           (rx_tick),
    .data           (captured_data),
    .rx_done        (data_received),
    .baud_gen_en    (rx_en),
    .idle           (rx_idle)
  );
  
endmodule