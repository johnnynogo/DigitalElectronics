library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top_task1_pll is
end entity tb_top_task1_pll;

architecture sim of tb_top_task1_pll is
    constant CLK_PERIOD : time     := 20 ns;
    constant H_DISPLAY  : positive := 8;
    constant H_FP       : positive := 2;
    constant H_SYNC     : positive := 3;
    constant H_BP       : positive := 2;
    constant V_DISPLAY  : positive := 6;
    constant V_FP       : positive := 1;
    constant V_SYNC     : positive := 2;
    constant V_BP       : positive := 1;
    constant CNT_W      : positive := 5;

    signal CLOCK_50     : std_logic                    := '0';
    signal KEY          : std_logic_vector(3 downto 0) := "1110";
    signal VGA_R        : std_logic_vector(7 downto 0);
    signal VGA_G        : std_logic_vector(7 downto 0);
    signal VGA_B        : std_logic_vector(7 downto 0);
    signal VGA_HS       : std_logic;
    signal VGA_VS       : std_logic;
    signal VGA_BLANK_N  : std_logic;
    signal VGA_SYNC_N   : std_logic;
    signal VGA_CLK      : std_logic;
begin
    uut : entity work.top_task1_pll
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
        CLOCK_50     => CLOCK_50,
        KEY          => KEY,
        VGA_R        => VGA_R,
        VGA_G        => VGA_G,
        VGA_B        => VGA_B,
        VGA_HS       => VGA_HS,
        VGA_VS       => VGA_VS,
        VGA_BLANK_N  => VGA_BLANK_N,
        VGA_SYNC_N   => VGA_SYNC_N,
        VGA_CLK      => VGA_CLK
    );

    clk_gen : process
    begin
        wait for CLK_PERIOD / 2;
        CLOCK_50 <= not CLOCK_50;
    end process clk_gen;

    stimulus : process
    begin
        KEY <= "1110";
        wait for 5 * CLK_PERIOD;
        KEY <= "1111";
        wait;
    end process stimulus;

end architecture sim;