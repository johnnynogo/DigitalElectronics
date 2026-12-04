	lab_nios_processor u0 (
		.hex4_export      (<connected-to-hex4_export>),      //       hex4.export
		.hex5_export      (<connected-to-hex5_export>),      //       hex5.export
		.keys_export      (<connected-to-keys_export>),      //       keys.export
		.hex0_export      (<connected-to-hex0_export>),      //       hex0.export
		.sdram_wire_addr  (<connected-to-sdram_wire_addr>),  // sdram_wire.addr
		.sdram_wire_ba    (<connected-to-sdram_wire_ba>),    //           .ba
		.sdram_wire_cas_n (<connected-to-sdram_wire_cas_n>), //           .cas_n
		.sdram_wire_cke   (<connected-to-sdram_wire_cke>),   //           .cke
		.sdram_wire_cs_n  (<connected-to-sdram_wire_cs_n>),  //           .cs_n
		.sdram_wire_dq    (<connected-to-sdram_wire_dq>),    //           .dq
		.sdram_wire_dqm   (<connected-to-sdram_wire_dqm>),   //           .dqm
		.sdram_wire_ras_n (<connected-to-sdram_wire_ras_n>), //           .ras_n
		.sdram_wire_we_n  (<connected-to-sdram_wire_we_n>),  //           .we_n
		.sdram_clk_clk    (<connected-to-sdram_clk_clk>),    //  sdram_clk.clk
		.clk_clk          (<connected-to-clk_clk>),          //        clk.clk
		.reset_reset      (<connected-to-reset_reset>),      //      reset.reset
		.hex1_export      (<connected-to-hex1_export>),      //       hex1.export
		.hex2_export      (<connected-to-hex2_export>),      //       hex2.export
		.hex3_export      (<connected-to-hex3_export>)       //       hex3.export
	);

