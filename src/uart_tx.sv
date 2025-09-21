typedef enum logic[3:0]
        {
          IDLE  = 4'b0001,
          START = 4'b0010,
          DATA  = 4'b0100,
          STOP  = 4'b1000
        } states;

//! Packages the data with start and stop bits
//! and sends it through the tx line when enabled.


module uart_tx (
  
  input  logic      clk,
  input  logic      aresetn,

  //! @virtualbus configurations These are the values of registers controlled by software.

  //! Determines how many stop bits are sent.
  //! 
  //! 00 = 1 bit ‖ 01 = 1.5 bit ‖ 1x = 2 bit
  input  logic[1:0] stop_bit_width,

  //! When this is set to 1, uart_tx starts sending data.
  input  logic      en,
  //! @end

  //! Data to be sent.
  input  logic[7:0] data,

  //! Emitted by the baud generator periodically when enabled.
  //!
  //! uart_tx takes action when this is set to 1.
  input  logic      tx_tick,

  output logic      half_bit_tick,
  output logic      baud_gen_en,

  //! Set for one clock cycle when data transmission is complete
  output logic      tx_done,

  output logic      tx
  );

  states state; //! The state FSM currently is in.
  states next;  //! The state FSM will take on the next clock cycle.

  logic [2:0] data_cnt; //! Counts the amount of data bits sent.

  always_ff @(posedge clk or negedge aresetn) begin : Sequential_FSM_Block
    if(!aresetn) state <= IDLE;
    else         state <= next;
    end

  always_comb begin : FSM_Combinational_Logic
    state = next;
    case (state)
    
      IDLE: begin
        if (en)             next = START;

      end
      START: begin
        if (tx_tick)        next = DATA;

      end
      DATA: begin
        if (data_cnt == '1) next = STOP;

      end
      STOP: begin
        
      end
      default: begin
        next = IDLE;
      end

    endcase


  end




endmodule
