	component lab_nios_processor is
		port (
			clk_clk         : in  std_logic                    := 'X';             -- clk
			reset_reset_n   : in  std_logic                    := 'X';             -- reset_n
			switches_export : in  std_logic_vector(7 downto 0) := (others => 'X'); -- export
			hex5_export     : out std_logic_vector(6 downto 0);                    -- export
			hex4_export     : out std_logic_vector(6 downto 0);                    -- export
			keys_export     : in  std_logic_vector(1 downto 0) := (others => 'X'); -- export
			leds_export     : out std_logic_vector(7 downto 0)                     -- export
		);
	end component lab_nios_processor;

	u0 : component lab_nios_processor
		port map (
			clk_clk         => CONNECTED_TO_clk_clk,         --      clk.clk
			reset_reset_n   => CONNECTED_TO_reset_reset_n,   --    reset.reset_n
			switches_export => CONNECTED_TO_switches_export, -- switches.export
			hex5_export     => CONNECTED_TO_hex5_export,     --     hex5.export
			hex4_export     => CONNECTED_TO_hex4_export,     --     hex4.export
			keys_export     => CONNECTED_TO_keys_export,     --     keys.export
			leds_export     => CONNECTED_TO_leds_export      --     leds.export
		);

