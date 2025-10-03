`include "/home/kaansamet/RTLProjects/UART/defines/uart_states.svh"

//! This module samples the data coming through the rx line according to
//! the UART protocol and sends a rx_done signal.
module uart_rx (
    input  logic      clk,
    input  logic      aresetn,
    input  logic      rx,

    //! Emitted by the baud generator periodically when enabled.
    //!
    //! uart_rx takes action when this is set to 1.
    input   logic      tick,

    //! Serial to Parallel Shift register storing the values of rx inside.
    //! Parallel shifting is done outside of the module, when rx_done is received.
    output  logic[7:0] data,

    //! Set for one clock cycle when data transmission is complete
    output  logic      rx_done,
    output  logic      baud_gen_en,

    output logic idle
  );

  states state; //! The state FSM currently is in.
  states next;  //! The state FSM will take on the next clock cycle.

  logic[3:0] tick_cnt; //! Counts the ticks received in order to oversample the rx line.

  logic sample; // When this is 1, rx is sampled.
  
  logic [2:0] data_cnt; //! Counts the amount of data bits received.

  assign idle = 1;

  assign sample = (tick_cnt == 4'b0111);
  //! Count every tick, sample at the half point of the transmitter.
  //! Reset when rx_done.
  always_ff @(posedge clk or negedge aresetn) begin : Tick_Counter
    if(!aresetn)      tick_cnt <= 0;
    else if(state == IDLE)  tick_cnt <= 0;
    else if(tick)     tick_cnt <= tick_cnt + 1;
  end

  always_ff @(posedge clk or negedge aresetn) begin : Data_Shift_Register
    if (!aresetn) data <= 0;
    else if (tick && sample) begin
      data    <= data >> 1;
      data[7] <= rx;
    end
  end

  //! Keeps track of the data bits.    
  always_ff @(posedge clk or negedge aresetn) begin : Data_Counter
    if      (!aresetn)                 data_cnt <= 0;
    else if (state == DATA && sample && tick)  data_cnt <= data_cnt + 1;
  end

  always_ff @(posedge clk or negedge aresetn) begin : Sequential_FSM_Block
    if (!aresetn) state <= IDLE;
    else          state <= next;
    end

  always_comb begin : FSM_Combinational_Logic
    next = state;
    rx_done = 0;
    case (state)
    
      IDLE: begin
        baud_gen_en = 0;
        if (rx == 0)                  next = START;

      end
      START: begin
        baud_gen_en = 1;
        if (tick && sample) begin
          if (rx == 0)                next = DATA;
          else                        next = IDLE;  
        end

      end
      DATA: begin
        baud_gen_en = 1;
        if (tick && sample && data_cnt == '1) next = STOP;
        
      end
      STOP: begin
        baud_gen_en = 1;
        if (tick && sample) begin
          if (rx == 1) begin
            next = IDLE;
            rx_done = 1;
          end else                    next= IDLE;
        end

      end
      default: begin
        baud_gen_en = 0;
        next = IDLE;
        
      end 
    endcase
  end
  
endmodule
