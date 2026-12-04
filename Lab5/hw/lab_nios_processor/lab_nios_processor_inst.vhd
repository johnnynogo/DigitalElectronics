	component lab_nios_processor is
		port (
			hex4_export      : out   std_logic_vector(6 downto 0);                     -- export
			hex5_export      : out   std_logic_vector(6 downto 0);                     -- export
			keys_export      : in    std_logic_vector(1 downto 0)  := (others => 'X'); -- export
			hex0_export      : out   std_logic_vector(6 downto 0);                     -- export
			sdram_wire_addr  : out   std_logic_vector(12 downto 0);                    -- addr
			sdram_wire_ba    : out   std_logic_vector(1 downto 0);                     -- ba
			sdram_wire_cas_n : out   std_logic;                                        -- cas_n
			sdram_wire_cke   : out   std_logic;                                        -- cke
			sdram_wire_cs_n  : out   std_logic;                                        -- cs_n
			sdram_wire_dq    : inout std_logic_vector(15 downto 0) := (others => 'X'); -- dq
			sdram_wire_dqm   : out   std_logic_vector(1 downto 0);                     -- dqm
			sdram_wire_ras_n : out   std_logic;                                        -- ras_n
			sdram_wire_we_n  : out   std_logic;                                        -- we_n
			sdram_clk_clk    : out   std_logic;                                        -- clk
			clk_clk          : in    std_logic                     := 'X';             -- clk
			reset_reset      : in    std_logic                     := 'X';             -- reset
			hex1_export      : out   std_logic_vector(6 downto 0);                     -- export
			hex2_export      : out   std_logic_vector(6 downto 0);                     -- export
			hex3_export      : out   std_logic_vector(6 downto 0)                      -- export
		);
	end component lab_nios_processor;

	u0 : component lab_nios_processor
		port map (
			hex4_export      => CONNECTED_TO_hex4_export,      --       hex4.export
			hex5_export      => CONNECTED_TO_hex5_export,      --       hex5.export
			keys_export      => CONNECTED_TO_keys_export,      --       keys.export
			hex0_export      => CONNECTED_TO_hex0_export,      --       hex0.export
			sdram_wire_addr  => CONNECTED_TO_sdram_wire_addr,  -- sdram_wire.addr
			sdram_wire_ba    => CONNECTED_TO_sdram_wire_ba,    --           .ba
			sdram_wire_cas_n => CONNECTED_TO_sdram_wire_cas_n, --           .cas_n
			sdram_wire_cke   => CONNECTED_TO_sdram_wire_cke,   --           .cke
			sdram_wire_cs_n  => CONNECTED_TO_sdram_wire_cs_n,  --           .cs_n
			sdram_wire_dq    => CONNECTED_TO_sdram_wire_dq,    --           .dq
			sdram_wire_dqm   => CONNECTED_TO_sdram_wire_dqm,   --           .dqm
			sdram_wire_ras_n => CONNECTED_TO_sdram_wire_ras_n, --           .ras_n
			sdram_wire_we_n  => CONNECTED_TO_sdram_wire_we_n,  --           .we_n
			sdram_clk_clk    => CONNECTED_TO_sdram_clk_clk,    --  sdram_clk.clk
			clk_clk          => CONNECTED_TO_clk_clk,          --        clk.clk
			reset_reset      => CONNECTED_TO_reset_reset,      --      reset.reset
			hex1_export      => CONNECTED_TO_hex1_export,      --       hex1.export
			hex2_export      => CONNECTED_TO_hex2_export,      --       hex2.export
			hex3_export      => CONNECTED_TO_hex3_export       --       hex3.export
		);

