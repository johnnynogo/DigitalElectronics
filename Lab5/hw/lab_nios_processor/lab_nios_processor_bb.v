
module lab_nios_processor (
	hex4_export,
	hex5_export,
	keys_export,
	hex0_export,
	sdram_wire_addr,
	sdram_wire_ba,
	sdram_wire_cas_n,
	sdram_wire_cke,
	sdram_wire_cs_n,
	sdram_wire_dq,
	sdram_wire_dqm,
	sdram_wire_ras_n,
	sdram_wire_we_n,
	sdram_clk_clk,
	clk_clk,
	reset_reset,
	hex1_export,
	hex2_export,
	hex3_export);	

	output	[6:0]	hex4_export;
	output	[6:0]	hex5_export;
	input	[1:0]	keys_export;
	output	[6:0]	hex0_export;
	output	[12:0]	sdram_wire_addr;
	output	[1:0]	sdram_wire_ba;
	output		sdram_wire_cas_n;
	output		sdram_wire_cke;
	output		sdram_wire_cs_n;
	inout	[15:0]	sdram_wire_dq;
	output	[1:0]	sdram_wire_dqm;
	output		sdram_wire_ras_n;
	output		sdram_wire_we_n;
	output		sdram_clk_clk;
	input		clk_clk;
	input		reset_reset;
	output	[6:0]	hex1_export;
	output	[6:0]	hex2_export;
	output	[6:0]	hex3_export;
endmodule
