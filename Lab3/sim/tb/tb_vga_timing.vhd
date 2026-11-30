library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_vga_timing is
end entity tb_vga_timing;

architecture sim of tb_vga_timing is
    constant CLK_PERIOD : time := 40 ns;
    constant H_DISPLAY  : positive := 8;
    constant H_FP       : positive := 2;
    constant H_SYNC     : positive := 3;
    constant H_BP       : positive := 2;
    constant V_DISPLAY  : positive := 6;
    constant V_FP       : positive := 1;
    constant V_SYNC     : positive := 2;
    constant V_BP       : positive := 1;
    constant CNT_W      : positive := 5;

    signal clk    : std_logic := '0';
    signal rst_n  : std_logic := '0';
    signal hcount : unsigned(CNT_W-1 downto 0);
    signal vcount : unsigned(CNT_W-1 downto 0);
    signal active : std_logic;
    signal hs_n   : std_logic;
    signal vs_n   : std_logic;
begin
    uut : entity work.vga_timing
    generic map (
        H_DISPLAY => H_DISPLAY,
        H_FP      => H_FP,
        H_SYNC    => H_SYNC,
        H_BP      => H_BP,
        V_DISPLAY => V_DISPLAY,
        V_FP      => V_FP,
        V_SYNC    => V_SYNC,
        V_BP      => V_BP,
        CNT_W     => CNT_W
    )

    port map (
        clk    => clk,
        rst_n  => rst_n,
        hcount => hcount,
        vcount => vcount,
        active => active,
        hs_n   => hs_n,
        vs_n   => vs_n
    );

    clk_gen : process
    begin
        wait for CLK_PERIOD / 2;
        clk <= not clk;
    end process clk_gen;

    stimulus : process
    begin
        rst_n <= '0';
        wait for 5 * CLK_PERIOD;
        rst_n <= '1';
        wait;
    end process stimulus;

end architecture sim;