.data
uart_addr: .word 0x10000000
baud:      .word 5208, 2604, 27 #Respectively; 9600, 19200 and 1843200
name:	   .string "KAANSAMETCEKMEZ"

.text

main:

	lw x1, uart_addr
	la x2, baud
	la x7, name
	li x6, 0x001 	 # CFG
	 
set_configs:
		  	 
	lw x3, 0(x2)   # BAUD
	sw x3, 0x00(x1)
	li x4, 0x00    # STP
	sw x4, 0x04(x1)
	
	sw x5, 0x0C(x1)
	
	li x10,  15 # Amount Of Letters in name
	tdr_loop:
		beqz x10, end
		addi x10,x10, -1
		lb x5, 0(x7)   # TDR
		addi x7,x7, 1 # Increment address
		sw x5, 0x0C(x1)
		
		
		li x9, 3 # (Bit Amount - 1) / instruction amount: 10-1/3
		mul x8, x9,x3 # Wait for (Bit Amount * Baud Rate) Clock cycles
		
		
		
		
		sw x6, 0x10(x1)
		wait_uart_loop:
			beq x8, x0, tdr_loop # Get Out of the loop if x8 == 0
			addi x8,x8, -1
			j wait_uart_loop
		
	
end:
	j end
	
