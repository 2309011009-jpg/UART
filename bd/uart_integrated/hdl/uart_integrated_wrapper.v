//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.1 (lin64) Build 6140274 Wed May 21 22:58:25 MDT 2025
//Date        : Tue Sep 30 14:33:49 2025
//Host        : LAPTOP-PALGQ262 running 64-bit Ubuntu 24.04.3 LTS
//Command     : generate_target uart_integrated_wrapper.bd
//Design      : uart_integrated_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module uart_integrated_wrapper
   (S_AXI_ACLK_0,
    S_AXI_ARESETN_0,
    rx_0,
    tx_0);
  input S_AXI_ACLK_0;
  input S_AXI_ARESETN_0;
  input rx_0;
  output tx_0;

  wire S_AXI_ACLK_0;
  wire S_AXI_ARESETN_0;
  wire rx_0;
  wire tx_0;

  uart_integrated uart_integrated_i
       (.S_AXI_ACLK_0(S_AXI_ACLK_0),
        .S_AXI_ARESETN_0(S_AXI_ARESETN_0),
        .rx_0(rx_0),
        .tx_0(tx_0));
endmodule
