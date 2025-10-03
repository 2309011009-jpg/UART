`include "/home/kaansamet/RTLProjects/UART/defines/uart_states.svh"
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
    input  logic      tick,

    output logic      tx,

    //! Set for one clock cycle when data transmission is complete
    output logic      tx_done,
    output logic      baud_gen_en,

    //! The baud generator counts until half when this value is set to 1.
    output logic      half_bit_tick,
    
    output logic      idle

  );

  states state; //! The state FSM currently is in.
  states next;  //! The state FSM will take on the next clock cycle.

  logic [2:0] data_cnt; //! Counts the amount of data bits sent.
  
  logic stop_bit_flag; //! Set to 1 when the first stop bit has been sent.

  assign idle = (state != DATA);

  always_ff @(posedge clk or negedge aresetn) begin : Sequential_FSM_Block
    if (!aresetn) state <= IDLE;
    else          state <= next;
    end

  //! Keeps track of the data bits.    
  always_ff @(posedge clk or negedge aresetn) begin : Data_Counter
    if      (!aresetn)                 data_cnt <= 0;
    else if (state == DATA && tick) data_cnt <= data_cnt + 1;
  end

  always_comb begin : FSM_Combinational_Logic
    next = state;
    tx_done = 0;
    case (state)
    
      IDLE: begin
        tx = 1;
        baud_gen_en = 0;
        if (en)                        next = START;

      end
      START: begin
        tx = 0;
        baud_gen_en = 1;
        if (tick)                   next = DATA;

      end
      DATA: begin
        tx = data[data_cnt];
        baud_gen_en = 1;
        if (tick && data_cnt == '1) next = STOP;

      end
      STOP: begin
        tx = 1;
        baud_gen_en = 1;
        if (tick) begin
          if(stop_bit_width == 2'b00) begin
              tx_done = 1;
              if (en)                  next = START;
              else                     next = IDLE;

          end else begin
              if(stop_bit_flag) begin
                tx_done = 1;
                if (en)                next = START;
                else                   next = IDLE;

                end
            end
        end


      end
      default: begin
        tx = 1;
        baud_gen_en = 0;
        next = IDLE;

      end
    endcase
  end

  //! When the first stop bit has been sent, sets stop_bit_flag so that the
  //! second tick transitions the state machine.
  //!
  //! If stop_bit_width is 01, sets half_bit_tick to 1.
  always_ff @(posedge clk or negedge aresetn) begin : Stop_Bit_Logic
    if (!aresetn)  begin
      stop_bit_flag <= 0;
      half_bit_tick <= 0;

    end else if (state == STOP) begin
      if (tick) begin
        stop_bit_flag <= 1;
        if (stop_bit_width == 2'b01) half_bit_tick <= 1;

      end
    end else begin
      stop_bit_flag <= 0;
      half_bit_tick <= 0;

    end
  end

endmodule
