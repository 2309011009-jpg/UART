`ifndef UART_DEFINES_VH
`define UART_DEFINES_VH

typedef enum logic[3:0]
        {
          IDLE  = 4'b0001,
          START = 4'b0010,
          DATA  = 4'b0100,
          STOP  = 4'b1000
        } states;

`endif