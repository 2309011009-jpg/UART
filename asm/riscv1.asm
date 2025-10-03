.data 0x10010000
baud:      .word 5760, 2880, 480, !!60, !!55, 48, !!24, 16 #Respectively; 9600, 19200, 115200, !!921600, !!1000000, 1152000, !!2304000, 3456000 with 55.296 MHz
name:	   .string "KAANSAMETCEKMEZ"

.text

# NOTES TO SELF
# 1-) YOU NEED A DUMMY WRITE OR ELSE THE DATA MEMORY DOES NOT WORK FOR REASONS UNKNOWN
# 2-) ADD A NOP BEFORE JUMP OR BRANCH
# 3-) USE ONLY REGISTERS X5-X7, X28-X31 when possible
# 4-) 3 NOPS at the beginning just in case	

main:
	nop
	nop
	nop
	
	# MEMORY ADDRESS 
	lui x5, 0x10010
	
	# UART ADDRESS
	lui x6, 0x10000
	
	# BAUD ADDRESS
	addi x18, x5, 0x00
	
	# DATA ADDRESS
	addi x19, x5, 0x20
	
	# LOOP NUMBER
	lui x20, 0x00
	
	li x21, 8
	li x22, 15
	config:
		nop
		nop
		nop
		
				
		# CAPTURE BAUD
		lw x0, 0x00(x18)
		lw x28, 0x00(x18)
		
		# CAPTURE DATA
		lb x0, 0x00(x19)
		lb x29, 0x00(x19)
		
		# CAPTURE STP
		lui x30, 0x00
		addi x30, x20, 0
		
		# CAPTURE CFG
		li x31, 0x001 
		
		# SET WAIT AMOUNT
		li x7, 5208
		
		
		# CONFIGURE & SEND
		sw x28, 0x00(x6)
		sw x29, 0x0C(x6)
		sw x30, 0x04(x6)
		sw x31, 0x10(x6)
		
		# STOP IT FROM TRANSMITTING FURTHER
		lui x31, 0x000
		sw x31, 0x10(x6)
		
		addi x19, x19, 0x01
		addi x20, x20, 0x01
		# STOP AFTER TRANSMITTING 4 TIMES
		nop
		bge  x20, x22  inf_loop
		nop
		bge  x20, x21, wait_uart_loop
		addi x18, x18, 0x04
		wait_uart_loop:
				nop
				nop
				nop
				beq x7, x0, config # Get Out of the loop if x8 == 0
				addi x7,x7, -1
				nop
				j wait_uart_loop
		
	inf_loop:
		nop
		j inf_loop
	
