
module lab_nios_processor (
	clk_clk,
	reset_reset_n,
	switches_export,
	hex5_export,
	hex4_export,
	keys_export,
	leds_export);	

	input		clk_clk;
	input		reset_reset_n;
	input	[7:0]	switches_export;
	output	[6:0]	hex5_export;
	output	[6:0]	hex4_export;
	input	[1:0]	keys_export;
	output	[7:0]	leds_export;
endmodule
