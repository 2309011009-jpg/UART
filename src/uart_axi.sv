// THIS FILE HAS BEEN MODIFIED.

////////////////////////////////////////////////////////////////////////////////
//
// Filename:	rtl/easyaxil.v
// {{{
// Project:	WB2AXIPSP: bus bridges and other odds and ends
//
// Purpose:	Demonstrates a simple AXI-Lite interface.
//
//	This was written in light of my last demonstrator, for which others
//	declared that it was much too complicated to understand.  The goal of
//	this demonstrator is to have logic that's easier to understand, use,
//	and copy as needed.
//
//	Since there are two basic approaches to AXI-lite signaling, both with
//	and without skidbuffers, this example demonstrates both so that the
//	differences can be compared and contrasted.
//
// Creator:	Dan Gisselquist, Ph.D.
//		Gisselquist Technology, LLC
//
////////////////////////////////////////////////////////////////////////////////
// }}}
// Copyright (C) 2019-2025, Gisselquist Technology, LLC
// {{{
// This file is part of the WB2AXIP project.
//
// The WB2AXIP project contains free software and gateware, licensed under the
// Apache License, Version 2.0 (the "License").  You may not use this project,
// or this file, except in compliance with the License.  You may obtain a copy
// of the License at
// }}}
//	http://www.apache.org/licenses/LICENSE-2.0
// {{{
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
// WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.  See the
// License for the specific language governing permissions and limitations
// under the License.
//
////////////////////////////////////////////////////////////////////////////////
//
`default_nettype none
// }}}
module	uart_axi #(
		// {{{
		//
		// Size of the AXI-lite bus.  These are fixed, since 1) AXI-lite
		// is fixed at a width of 32-bits by Xilinx def'n, and 2) since
		// we only ever have 4 configuration words.
		parameter	C_AXI_ADDR_WIDTH = 5,
		parameter	C_AXI_DATA_WIDTH = 32,
		parameter [0:0]	OPT_SKIDBUFFER = 1'b0,
		parameter [0:0]	OPT_LOWPOWER = 1
		// }}}
	) (
		// {{{
		input	wire					S_AXI_ACLK,
		input	wire					S_AXI_ARESETN,
		//
		input	wire					S_AXI_AWVALID,
		output	wire					S_AXI_AWREADY,
		input	wire	[C_AXI_ADDR_WIDTH-1:0]		S_AXI_AWADDR,
		input	wire	[2:0]				S_AXI_AWPROT,
		//
		input	wire					S_AXI_WVALID,
		output	wire					S_AXI_WREADY,
		input	wire	[C_AXI_DATA_WIDTH-1:0]		S_AXI_WDATA,
		input	wire	[C_AXI_DATA_WIDTH/8-1:0]	S_AXI_WSTRB,
		//
		output	wire					S_AXI_BVALID,
		input	wire					S_AXI_BREADY,
		output	wire	[1:0]				S_AXI_BRESP,
		//
		input	wire					S_AXI_ARVALID,
		output	wire					S_AXI_ARREADY,
		input	wire	[C_AXI_ADDR_WIDTH-1:0]		S_AXI_ARADDR,
		input	wire	[2:0]				S_AXI_ARPROT,
		//
		output	wire					S_AXI_RVALID,
		input	wire					S_AXI_RREADY,
		output	wire	[C_AXI_DATA_WIDTH-1:0]		S_AXI_RDATA,
		output	wire	[1:0]				S_AXI_RRESP,
		// }}}

		input wire tx_idle,
		input wire rx_idle,

		input  wire [7:0] captured_data,
	  input  wire  data_received,
		input  wire  transmit_complete,
		output reg	[31:0] UART_CPB,
		output reg	[31:0] UART_STP,
		output reg	[31:0] UART_TDR,
		output reg	[31:0] UART_CFG
	);

	////////////////////////////////////////////////////////////////////////
	//
	// Register/wire signal declarations
	// {{{
	////////////////////////////////////////////////////////////////////////
	//
	localparam	ADDRLSB = 0;

	wire	i_reset = !S_AXI_ARESETN;

	wire				axil_write_ready;
	wire	[C_AXI_ADDR_WIDTH-ADDRLSB-1:0]	awskd_addr;
	//
	wire	[C_AXI_DATA_WIDTH-1:0]	wskd_data;
	wire [C_AXI_DATA_WIDTH/8-1:0]	wskd_strb;
	reg				axil_bvalid;
	//
	wire				axil_read_ready;
	wire	[C_AXI_ADDR_WIDTH-ADDRLSB-1:0]	arskd_addr;
	reg	[C_AXI_DATA_WIDTH-1:0]	axil_read_data;
	reg				axil_read_valid;

	reg	[31:0] UART_RDR;
	wire	[31:0] wskd_UART_CPB, wskd_UART_STP, wskd_UART_RDR, wskd_UART_TDR, wskd_UART_CFG;
	// }}}
	////////////////////////////////////////////////////////////////////////
	//
	// AXI-lite signaling
	//
	////////////////////////////////////////////////////////////////////////
	//
	// {{{

 	assign axil_read_ready = 1;
	assign S_AXI_ARREADY = 1;
	assign axil_write_ready = (tx_idle && rx_idle);

	//
	// Write signaling
	//
	// {{{


	always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
	if (i_reset)
		axil_bvalid <= 0;
	else if (axil_write_ready)
		axil_bvalid <= 1;
	else if (S_AXI_BREADY)
		axil_bvalid <= 0;

	assign	S_AXI_BVALID = axil_bvalid;
	assign	S_AXI_BRESP = 2'b00;
	// }}}

	//
	// Read signaling
	//
	// {{{

	always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
	if (i_reset)
		axil_read_valid <= 1'b0;
	else if (axil_read_ready)
		axil_read_valid <= 1'b1;
	else if (S_AXI_RREADY)
		axil_read_valid <= 1'b0;

	assign	S_AXI_RVALID = axil_read_valid;
	assign	S_AXI_RDATA  = axil_read_data;
	assign	S_AXI_RRESP = 2'b00;
	// }}}

	// }}}
	////////////////////////////////////////////////////////////////////////
	//
	// AXI-lite register logic
	//
	////////////////////////////////////////////////////////////////////////
	//
	// {{{

	// apply_wstrb(old_data, new_data, write_strobes)
	assign	wskd_UART_CPB = apply_wstrb(UART_CPB, wskd_data, wskd_strb);
	assign	wskd_UART_STP = apply_wstrb(UART_STP, wskd_data, wskd_strb);
	assign	wskd_UART_RDR = apply_wstrb(UART_RDR, wskd_data, wskd_strb);
	assign	wskd_UART_TDR = apply_wstrb(UART_TDR, wskd_data, wskd_strb);
	assign	wskd_UART_CFG = apply_wstrb(UART_CFG, wskd_data, wskd_strb);

	always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
	if (i_reset)
	begin
	  UART_CPB <= 0;
		UART_STP <= 0;
		UART_RDR <= 0;
		UART_TDR <= 0;
		UART_CFG <= 0;
	end else begin
		if(data_received) begin
			UART_RDR[7:0] <= captured_data;
			UART_CFG[1]   <= 1;
		end
		if(transmit_complete) begin
			UART_CFG[2]   <= 1;
		end
		
		if (axil_write_ready)
	begin
		case(awskd_addr)
		5'h00:  UART_CPB <= wskd_UART_CPB;
		5'h04:	UART_STP <= wskd_UART_STP;
  //5'h08:	UART_RDR <= wskd_UART_RDR; THIS REGISTER IS READ-ONLY
		5'h0C:	UART_TDR <= wskd_UART_TDR;
		5'h10:  UART_CFG <= wskd_UART_CFG;
		endcase
	end
end

	always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN)
	if (OPT_LOWPOWER && !S_AXI_ARESETN)
		axil_read_data <= 0;
	else if (!S_AXI_RVALID || S_AXI_RREADY)
	begin
		case(arskd_addr)
		5'h00:	axil_read_data	<= UART_CPB;
		5'h04:	axil_read_data	<= UART_STP;
		5'h08:	axil_read_data	<= UART_RDR;
		5'h0C:	axil_read_data	<= UART_TDR;
		5'h10:	axil_read_data	<= UART_CFG;
		endcase

		if (OPT_LOWPOWER && !axil_read_ready)
			axil_read_data <= 0;
	end

	function [C_AXI_DATA_WIDTH-1:0]	apply_wstrb;
		input	[C_AXI_DATA_WIDTH-1:0]		prior_data;
		input	[C_AXI_DATA_WIDTH-1:0]		new_data;
		input	[C_AXI_DATA_WIDTH/8-1:0]	wstrb;

		integer	k;
		for(k=0; k<C_AXI_DATA_WIDTH/8; k=k+1)
		begin
			apply_wstrb[k*8 +: 8]
				= wstrb[k] ? new_data[k*8 +: 8] : prior_data[k*8 +: 8];
		end
	endfunction
	// }}}


endmodule
