library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_frame_ctrl is
end entity tb_frame_ctrl;

architecture sim of tb_frame_ctrl is
    constant CLK_PERIOD : time := 40 ns;
    constant BASE_COUNT : positive := 1;

    signal clk       : std_logic := '0';
    signal rst_n     : std_logic := '0';
    signal sw        : std_logic_vector(1 downto 0) := "00";
    signal frame_sel : unsigned(1 downto 0);
begin
    uut : entity work.frame_ctrl
    generic map (BASE_COUNT => BASE_COUNT)
    port map (
        clk       => clk,
        rst_n     => rst_n,
        sw        => sw,
        frame_sel => frame_sel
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

        sw <= "00";
        wait for 200 * CLK_PERIOD;

        sw <= "01";
        wait for 200 * CLK_PERIOD;

        sw <= "10";
        wait for 200 * CLK_PERIOD;

        sw <= "11";
        wait for 200 * CLK_PERIOD;

        wait;
    end process stimulus;
end architecture sim;