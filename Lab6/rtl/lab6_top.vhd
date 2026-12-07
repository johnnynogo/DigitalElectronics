library ieee;
use ieee.std_logic_1164.all;

entity lab6_top is
    port (
        CLOCK_50   : in    std_logic;
        KEY        : in    std_logic_vector(2 downto 0);
        HEX0       : out   std_logic_vector(6 downto 0);
        HEX1       : out   std_logic_vector(6 downto 0);
        LEDR       : out   std_logic_vector(1 downto 0);
        GPIO_0     : out   std_logic_vector(1 downto 0);
        DRAM_ADDR  : out   std_logic_vector(12 downto 0);
        DRAM_BA    : out   std_logic_vector(1 downto 0);
        DRAM_CAS_N : out   std_logic;
        DRAM_RAS_N : out   std_logic;
        DRAM_CLK   : out   std_logic;
        DRAM_CKE   : out   std_logic;
        DRAM_CS_N  : out   std_logic;
        DRAM_WE_N  : out   std_logic;
        DRAM_UDQM  : out   std_logic;
        DRAM_LDQM  : out   std_logic;
        DRAM_DQ    : inout std_logic_vector(15 downto 0)
    );
end entity lab6_top;

architecture rtl of lab6_top is

    component lab_nios_processor is
        port (
            clk_clk          : in    std_logic := 'X';
            reset_reset      : in    std_logic := 'X';
            value_export     : out   std_logic_vector(7 downto 0);
            f0_sel_export    : out   std_logic_vector(1 downto 0);
            sdram_wire_addr  : out   std_logic_vector(12 downto 0);
            sdram_wire_ba    : out   std_logic_vector(1 downto 0);
            sdram_wire_cas_n : out   std_logic;
            sdram_wire_cke   : out   std_logic;
            sdram_wire_cs_n  : out   std_logic;
            sdram_wire_dqm   : out   std_logic_vector(1 downto 0);
            sdram_wire_ras_n : out   std_logic;
            sdram_wire_we_n  : out   std_logic;
            sdram_clk_clk    : out   std_logic;
            sdram_wire_dq    : inout std_logic_vector(15 downto 0) := (others => 'X')
        );
    end component lab_nios_processor;

    signal en     : std_logic;
    signal rst    : std_logic;
    signal rst_n  : std_logic;
    signal value  : std_logic_vector(7 downto 0);
    signal f0_sel : std_logic_vector(1 downto 0);

begin

    rst   <= not KEY(0);
    rst_n <= KEY(0);

    u0 : component lab_nios_processor
        port map (
            clk_clk           => CLOCK_50,
            reset_reset       => rst,
            value_export      => value,
            f0_sel_export     => f0_sel,
            sdram_wire_addr   => DRAM_ADDR,
            sdram_wire_ba     => DRAM_BA,
            sdram_wire_cas_n  => DRAM_CAS_N,
            sdram_wire_cke    => DRAM_CKE,
            sdram_wire_cs_n   => DRAM_CS_N,
            sdram_wire_dq     => DRAM_DQ,
            sdram_wire_dqm(1) => DRAM_UDQM,
            sdram_wire_dqm(0) => DRAM_LDQM,
            sdram_wire_ras_n  => DRAM_RAS_N,
            sdram_wire_we_n   => DRAM_WE_N,
            sdram_clk_clk     => DRAM_CLK
        );

    u_f0 : entity work.f0_enable_gen
        port map (
            clk    => CLOCK_50,
            rst_n  => rst_n,
            f0_sel => f0_sel,
            en     => en
        );

    u_pwm : entity work.pwm_dac
        port map (
            clk     => CLOCK_50,
            rst_n   => rst_n,
            en      => en,
            value   => value,
            pwm_out => GPIO_0(0)
        );

    u_pdm : entity work.pdm_dac
        port map (
            clk     => CLOCK_50,
            rst_n   => rst_n,
            en      => en,
            value   => value,
            pdm_out => GPIO_0(1)
        );

    u_hex0 : entity work.hex_to_7seg
        port map (
            nibble => value(3 downto 0),
            seg_n  => HEX0
        );

    u_hex1 : entity work.hex_to_7seg
        port map (
            nibble => value(7 downto 4),
            seg_n  => HEX1
        );
    
    LEDR <= f0_sel;
end architecture rtl;