`include "/home/kaansamet/RTLProjects/UART/defines/uart_addresses.svh"

module uart_axi (

    input   logic           S_AXI_ACLK,
    input   logic           S_AXI_ARESETN,

    //AXI Write Address Kanalı
    input   logic   [4:0]   S_AXI_AWADDR,
    input   logic           S_AXI_AWVALID,
    output  logic           S_AXI_AWREADY,

    // AXI Write Data Kanalı
    input   logic   [31:0]  S_AXI_WDATA,
    input   logic           S_AXI_WVALID,
    output  logic           S_AXI_WREADY,

    // AXI Write Response Kanalı
    input   logic           S_AXI_BREADY,
    output  logic   [1:0]   S_AXI_BRESP,
    output  logic           S_AXI_BVALID,

    // AXI Read Adress Kanalı
    input   logic   [4:0]   S_AXI_ARADDR,
    input   logic           S_AXI_ARVALID,
    output  logic           S_AXI_ARREADY,

    // AXI Read Data Kanalı
    output  logic   [31:0]  S_AXI_RDATA,
    output  logic           S_AXI_RVALID,
    input   logic           S_AXI_RREADY,

    // AXI Read Response Kanalı
    output  logic   [1:0]   S_AXI_RRESP,

    input  logic            tx_idle,
    input  logic            rx_idle,

    input  logic [7:0]      captured_data,
    input  logic            data_received,
    input  logic            transmit_complete,

    output logic [31:0]     UART_CPB,
    output logic [31:0]     UART_STP,
    output logic [31:0]     UART_RDR,
    output logic [31:0]     UART_TDR,
    output logic [31:0]     UART_CFG
);

// Read Operasyonları için
assign S_AXI_RRESP = 2'b00; // Her koşulda Okay
always_ff @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
    if(!S_AXI_ARESETN) begin
        S_AXI_RDATA   <= 0;
        S_AXI_RVALID  <= 0; 
        S_AXI_ARREADY <= 1;
    end
    else begin
        if(S_AXI_ARREADY && S_AXI_ARVALID) begin
            S_AXI_ARREADY <= 0;
            S_AXI_RVALID  <= 1;
            case(S_AXI_ARADDR)
                `UART_CPB_ADDR:  S_AXI_RDATA <= UART_CPB;
                `UART_STP_ADDR:  S_AXI_RDATA <= UART_STP;
                `UART_RDR_ADDR:  S_AXI_RDATA <= UART_RDR;
                `UART_TDR_ADDR:  S_AXI_RDATA <= UART_TDR;
                `UART_CFG_ADDR:  S_AXI_RDATA <= UART_CFG;
            endcase
        end
        if(S_AXI_RREADY && S_AXI_RVALID) begin 
            S_AXI_ARREADY <= 1;
            S_AXI_RVALID  <= 0;
        end
    end

// Write Operasyonu
logic   [31:0]  awaddr;
logic   [31:0]  wdata;

logic address_received;
logic write_received;

assign S_AXI_BRESP = 2'b00;
always_ff @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
    if(!S_AXI_ARESETN) begin
        UART_CPB            <= 0;
        UART_STP            <= 0;
        UART_TDR            <= 0;
        UART_RDR     			  <= 0;
        UART_CFG            <= 0;
        S_AXI_AWREADY       <= 1;
        S_AXI_WREADY        <= 0;
        S_AXI_BVALID        <= 0;
        awaddr              <= 0;
        wdata               <= 0;
        address_received    <= 0;
        write_received      <= 0;
    end
    else begin
        if(S_AXI_AWREADY && S_AXI_AWVALID) begin
            S_AXI_AWREADY    <= 0;
            awaddr           <= S_AXI_AWADDR;
            address_received <= 1;
        end
        
        if(rx_idle && tx_idle && !write_received) S_AXI_WREADY <= 1;
        else                                      S_AXI_WREADY <= 0;
        
        if(S_AXI_WREADY && S_AXI_WVALID) begin
            wdata           <= S_AXI_WDATA;
            write_received  <= 1;
            S_AXI_WREADY    <= 0;
        end
        
        if(address_received && write_received) begin
            address_received <= 0;
            write_received   <= 0;
            S_AXI_BVALID     <= 1;
            S_AXI_AWREADY    <= 1;
            case(awaddr)
                `UART_CPB_ADDR: UART_CPB <= wdata;
                `UART_STP_ADDR: UART_STP <= wdata;
                `UART_TDR_ADDR: UART_TDR <= wdata;
                `UART_CFG_ADDR: UART_CFG <= wdata;
            endcase
        end
        
        if(S_AXI_BVALID && S_AXI_BREADY) S_AXI_BVALID <= 0;
     
        if(data_received) begin
					UART_CFG[1] 	<= 1;
					UART_RDR[7:0] <= captured_data;
				end
        if(transmit_complete) begin
            UART_CFG[2] <= 1;
        end
    end

endmodule