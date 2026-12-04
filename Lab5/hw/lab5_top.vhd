library ieee;
use ieee.std_logic_1164.all;

entity lab5_top is
    port (
        CLOCK_50   : in    std_logic;
        KEY        : in    std_logic_vector(2 downto 0);
        HEX0       : out   std_logic_vector(6 downto 0);
        HEX1       : out   std_logic_vector(6 downto 0);
        HEX2       : out   std_logic_vector(6 downto 0);
        HEX3       : out   std_logic_vector(6 downto 0);
        HEX4       : out   std_logic_vector(6 downto 0);
        HEX5       : out   std_logic_vector(6 downto 0);
        DRAM_DQ    : inout std_logic_vector(15 downto 0);
        DRAM_ADDR  : out   std_logic_vector(12 downto 0);
        DRAM_BA    : out   std_logic_vector(1 downto 0);
        DRAM_CAS_N : out   std_logic;
        DRAM_RAS_N : out   std_logic;
        DRAM_CLK   : out   std_logic;
        DRAM_CKE   : out   std_logic;
        DRAM_CS_N  : out   std_logic;
        DRAM_WE_N  : out   std_logic;
        DRAM_UDQM  : out   std_logic;
        DRAM_LDQM  : out   std_logic
    );
end entity lab5_top;

architecture rtl of lab5_top is

    component lab_nios_processor is
        port (
            hex4_export      : out   std_logic_vector(6 downto 0);
            hex5_export      : out   std_logic_vector(6 downto 0);
            keys_export      : in    std_logic_vector(1 downto 0)  := (others => 'X');
            hex0_export      : out   std_logic_vector(6 downto 0);
            sdram_wire_addr  : out   std_logic_vector(12 downto 0);
            sdram_wire_ba    : out   std_logic_vector(1 downto 0);
            sdram_wire_cas_n : out   std_logic;
            sdram_wire_cke   : out   std_logic;
            sdram_wire_cs_n  : out   std_logic;
            sdram_wire_dq    : inout std_logic_vector(15 downto 0) := (others => 'X');
            sdram_wire_dqm   : out   std_logic_vector(1 downto 0);
            sdram_wire_ras_n : out   std_logic;
            sdram_wire_we_n  : out   std_logic;
            sdram_clk_clk    : out   std_logic;
            clk_clk          : in    std_logic                     := 'X';
            reset_reset      : in    std_logic                     := 'X';
            hex1_export      : out   std_logic_vector(6 downto 0);
            hex2_export      : out   std_logic_vector(6 downto 0);
            hex3_export      : out   std_logic_vector(6 downto 0)
        );
    end component lab_nios_processor;

    signal rst : std_logic;

begin

    rst <= not KEY(0);  -- KEY is active-low, Nios reset is active-high

    u0 : component lab_nios_processor
        port map (
            clk_clk          => CLOCK_50,
            reset_reset      => rst,
            keys_export      => KEY(2 downto 1),
            hex0_export      => HEX0,
            hex1_export      => HEX1,
            hex2_export      => HEX2,
            hex3_export      => HEX3,
            hex4_export      => HEX4,
            hex5_export      => HEX5,
            sdram_wire_addr  => DRAM_ADDR,
            sdram_wire_ba    => DRAM_BA,
            sdram_wire_cas_n => DRAM_CAS_N,
            sdram_wire_cke   => DRAM_CKE,
            sdram_wire_cs_n  => DRAM_CS_N,
            sdram_wire_dq    => DRAM_DQ,
            sdram_wire_dqm(1) => DRAM_UDQM,
            sdram_wire_dqm(0) => DRAM_LDQM,
            sdram_wire_ras_n => DRAM_RAS_N,
            sdram_wire_we_n  => DRAM_WE_N,
            sdram_clk_clk    => DRAM_CLK
        );

end architecture rtl;