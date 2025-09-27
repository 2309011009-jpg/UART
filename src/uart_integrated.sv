module uart_integrated (
  input   logic clk,
  input   logic aresetn,

  input   logic rx,
  output  logic tx
);
  
  logic  S_AXI_AWVALID;
  logic  S_AXI_AWREADY;
  logic [31:0] S_AXI_AWADDR;
  logic  S_AXI_WVALID;
  logic  S_AXI_WREADY;
  logic [31:0] S_AXI_WDATA;
  logic [3:0] S_AXI_WSTRB;
  logic  S_AXI_BVALID;
  logic  S_AXI_BREADY;
  logic [1:0] S_AXI_BRESP;
  logic  S_AXI_ARVALID;
  logic  S_AXI_ARREADY;
  logic [31:0] S_AXI_ARADDR;
  logic  S_AXI_RVALID;
  logic  S_AXI_RREADY;
  logic [31:0] S_AXI_RDATA;
  logic [1:0] S_AXI_RRESP;
 
  logic [2:0] S_AXI_AWPROT;
  logic [2:0] S_AXI_ARPROT;

  logic  S_AXI_AWVALID_instr;
  logic  S_AXI_AWREADY_instr;
  logic [31:0] S_AXI_AWADDR_instr;
  logic  S_AXI_WVALID_instr;
  logic  S_AXI_WREADY_instr;
  logic [31:0] S_AXI_WDATA_instr;
  logic [3:0] S_AXI_WSTRB_instr;
  logic  S_AXI_BVALID_instr;
  logic  S_AXI_BREADY_instr;
  logic [1:0] S_AXI_BRESP_instr;
  logic  S_AXI_ARVALID_instr;
  logic  S_AXI_ARREADY_instr;
  logic [31:0] S_AXI_ARADDR_instr;
  logic  S_AXI_RVALID_instr;
  logic  S_AXI_RREADY_instr;
  logic [31:0] S_AXI_RDATA_instr;
  logic [1:0] S_AXI_RRESP_instr;
 
  logic [2:0] S_AXI_AWPROT_instr;
  logic [2:0] S_AXI_ARPROT_instr;

  logic instr_req_o;
  logic instr_gnt_i;
  logic instr_rvalid_i;
  logic [31:0] instr_addr_o;
  logic [31:0] instr_rdata_i;

  logic data_req_o;
  logic data_gnt_i;
  logic data_rvalid_i;
  logic data_we_o;
  logic [ 3:0] data_be_o;
  logic [31:0] data_addr_o;
  logic [31:0] data_wdata_o;
  logic [31:0] data_rdata_i;


  logic [11:0] rom_addr;
  logic        rom_en;
  logic        rom_clk;
  logic [31:0] rom_dout;




uart_top  uart_top_inst (
    .S_AXI_ACLK       (clk),
    .S_AXI_ARESETN    (aresetn),
    .S_AXI_AWVALID    (S_AXI_AWVALID),
    .S_AXI_AWREADY    (S_AXI_AWREADY),
    .S_AXI_AWADDR     (S_AXI_AWADDR[4:0]),
    .S_AXI_AWPROT     (S_AXI_AWPROT),
    .S_AXI_WVALID     (S_AXI_WVALID),
    .S_AXI_WREADY     (S_AXI_WREADY),
    .S_AXI_WDATA      (S_AXI_WDATA),
    .S_AXI_WSTRB      (S_AXI_WSTRB),
    .S_AXI_BVALID     (S_AXI_BVALID),
    .S_AXI_BREADY     (S_AXI_BREADY),
    .S_AXI_BRESP      (S_AXI_BRESP),
    .S_AXI_ARVALID    (S_AXI_ARVALID),
    .S_AXI_ARREADY    (S_AXI_ARREADY),
    .S_AXI_ARADDR     (S_AXI_ARADDR[4:0]),
    .S_AXI_ARPROT     (S_AXI_ARPROT),
    .S_AXI_RVALID     (S_AXI_RVALID),
    .S_AXI_RREADY     (S_AXI_RREADY),
    .S_AXI_RDATA      (S_AXI_RDATA),
    .S_AXI_RRESP      (S_AXI_RRESP),
    .rx               (rx),
    .tx               (tx)
  );



  core2axi # (
    .AXI4_ADDRESS_WIDTH(32),
    .AXI4_RDATA_WIDTH(32),
    .AXI4_WDATA_WIDTH(32),
    .AXI4_ID_WIDTH(16),
    .AXI4_USER_WIDTH(16),
    .REGISTERED_GRANT("FALSE")
  )
  core2axi_data (
    .clk_i(clk),
    .rst_ni(aresetn),
    .data_req_i(data_req_o),
    .data_gnt_o(data_gnt_i),
    .data_rvalid_o(data_rvalid_i),
    .data_addr_i(data_addr_o),
    .data_we_i(data_we_o),
    .data_be_i(data_be_o),
    .data_rdata_o(data_rdata_i),
    .data_wdata_i(data_wdata_o),
    .aw_id_o(),
    .aw_addr_o(S_AXI_AWADDR),
    .aw_len_o(),
    .aw_size_o(),
    .aw_burst_o(),
    .aw_lock_o(),
    .aw_cache_o(),
    .aw_prot_o(),
    .aw_region_o(),
    .aw_user_o(),
    .aw_qos_o(),
    .aw_valid_o(S_AXI_AWVALID),
    .aw_ready_i(S_AXI_AWREADY),
    .w_data_o(S_AXI_WDATA),
    .w_strb_o(S_AXI_WSTRB),
    .w_last_o(),
    .w_user_o(),
    .w_valid_o(S_AXI_WVALID),
    .w_ready_i(S_AXI_WREADY),
    .b_id_i(),
    .b_resp_i(S_AXI_BRESP),
    .b_valid_i(S_AXI_BVALID),
    .b_user_i(),
    .b_ready_o(S_AXI_BREADY),
    .ar_id_o(),
    .ar_addr_o(S_AXI_ARADDR),
    .ar_len_o(),
    .ar_size_o(),
    .ar_burst_o(),
    .ar_lock_o(),
    .ar_cache_o(),
    .ar_prot_o(),
    .ar_region_o(),
    .ar_user_o(),
    .ar_qos_o(),
    .ar_valid_o(S_AXI_ARVALID),
    .ar_ready_i(S_AXI_ARREADY),
    .r_id_i(),
    .r_data_i(S_AXI_RDATA),
    .r_resp_i(S_AXI_RRESP),
    .r_last_i(),
    .r_user_i(),
    .r_valid_i(S_AXI_RVALID),
    .r_ready_o(S_AXI_RREADY)
  );

  core2axi # (
    .AXI4_ADDRESS_WIDTH(32),
    .AXI4_RDATA_WIDTH(32),
    .AXI4_WDATA_WIDTH(32),
    .AXI4_ID_WIDTH(16),
    .AXI4_USER_WIDTH(16),
    .REGISTERED_GRANT("FALSE")
  )
  core2axi_instr (
    .clk_i(clk),
    .rst_ni(aresetn),
    .data_req_i(instr_req_o),
    .data_gnt_o(instr_gnt_i),
    .data_rvalid_o(instr_rvalid_i),
    .data_addr_i(instr_addr_o),
    .data_we_i(),
    .data_be_i(),
    .data_rdata_o(instr_rdata_i),
    .data_wdata_i(),
    .aw_id_o(),
    .aw_addr_o(S_AXI_AWADDR_instr),
    .aw_len_o(),
    .aw_size_o(),
    .aw_burst_o(),
    .aw_lock_o(),
    .aw_cache_o(),
    .aw_prot_o(S_AXI_AWPROT_instr),
    .aw_region_o(),
    .aw_user_o(),
    .aw_qos_o(),
    .aw_valid_o(S_AXI_AWVALID_instr),
    .aw_ready_i(S_AXI_AWREADY_instr),
    .w_data_o(S_AXI_WDATA_instr),
    .w_strb_o(S_AXI_WSTRB_instr),
    .w_last_o(),
    .w_user_o(),
    .w_valid_o(S_AXI_WVALID_instr),
    .w_ready_i(S_AXI_WREADY_instr),
    .b_id_i(),
    .b_resp_i(S_AXI_BRESP_instr),
    .b_valid_i(S_AXI_BVALID_instr),
    .b_user_i(),
    .b_ready_o(S_AXI_BREADY_instr),
    .ar_id_o(),
    .ar_addr_o(S_AXI_ARADDR_instr),
    .ar_len_o(),
    .ar_size_o(),
    .ar_burst_o(),
    .ar_lock_o(),
    .ar_cache_o(),
    .ar_prot_o(S_AXI_ARPROT_instr),
    .ar_region_o(),
    .ar_user_o(),
    .ar_qos_o(),
    .ar_valid_o(S_AXI_ARVALID_instr),
    .ar_ready_i(S_AXI_ARREADY_instr),
    .r_id_i(),
    .r_data_i(S_AXI_RDATA_instr),
    .r_resp_i(S_AXI_RRESP_instr),
    .r_last_i(),
    .r_user_i(),
    .r_valid_i(S_AXI_RVALID_instr),
    .r_ready_o(S_AXI_RREADY_instr)
  );

axi_bram_ctrl_0 rom_controller(

    .s_axi_aclk       (clk),
    .s_axi_aresetn    (aresetn),
    .s_axi_awvalid    (S_AXI_AWVALID_instr),
    .s_axi_awready    (S_AXI_AWREADY_instr),
    .s_axi_awaddr     (S_AXI_AWADDR_instr[12:0]),
    .s_axi_awprot     (S_AXI_AWPROT_instr),
    .s_axi_wvalid     (S_AXI_WVALID_instr),
    .s_axi_wready     (S_AXI_WREADY_instr),
    .s_axi_wdata      (S_AXI_WDATA_instr),
    .s_axi_wstrb      (S_AXI_WSTRB_instr),
    .s_axi_bvalid     (S_AXI_BVALID_instr),
    .s_axi_bready     (S_AXI_BREADY_instr),
    .s_axi_bresp      (S_AXI_BRESP_instr),
    .s_axi_arvalid    (S_AXI_ARVALID_instr),
    .s_axi_arready    (S_AXI_ARREADY_instr),
    .s_axi_araddr     (S_AXI_ARADDR_instr[12:0]),
    .s_axi_arprot     (S_AXI_ARPROT_instr),
    .s_axi_rvalid     (S_AXI_RVALID_instr),
    .s_axi_rready     (S_AXI_RREADY_instr),
    .s_axi_rdata      (S_AXI_RDATA_instr),
    .s_axi_rresp      (S_AXI_RRESP_instr),
    
    .bram_addr_a(rom_addr),
    .bram_clk_a(rom_clk),
    .bram_rddata_a(rom_dout),
    .bram_en_a(rom_en)
);

blk_mem_gen_0 bootrom(
.addra(rom_addr >> 2),
.clka(rom_clk),
.douta(rom_dout),
.ena(rom_en)

);

cv32e40p_top # (
    .COREV_PULP(0),
    .COREV_CLUSTER(0),
    .FPU(0),
    .FPU_ADDMUL_LAT(0),
    .FPU_OTHERS_LAT(0),
    .ZFINX(0),
    .NUM_MHPMCOUNTERS(1)
  )
  cv32e40p_top_inst (
    .clk_i                  (clk),
    .rst_ni                 (aresetn),
    .pulp_clock_en_i        (0),
    .scan_cg_en_i           (0),
    .boot_addr_i            (32'h1000_0000),
    .mtvec_addr_i           (32'h0000_0000),
    .dm_halt_addr_i         (32'h0000_0000),
    .hart_id_i              (),
    .dm_exception_addr_i    (0000_0000),
    .instr_req_o            (instr_req_o),
    .instr_gnt_i            (instr_gnt_i),
    .instr_rvalid_i         (instr_rvalid_i),
    .instr_addr_o           (instr_addr_o),
    .instr_rdata_i          (instr_rdata_i),
    .data_req_o             (data_req_o),
    .data_gnt_i             (data_gnt_i),
    .data_rvalid_i          (data_rvalid_i),
    .data_we_o              (data_we_o),
    .data_be_o              (data_be_o),
    .data_addr_o            (data_addr_o),
    .data_wdata_o           (data_wdata_o),
    .data_rdata_i           (data_rdata_i),
    .irq_i                  (0),
    .irq_ack_o              (),
    .irq_id_o               (),
    .debug_req_i            (0),
    .debug_havereset_o      (),
    .debug_running_o        (),
    .debug_halted_o         (),
    .fetch_enable_i         (1),
    .core_sleep_o           ()
  );


endmodule