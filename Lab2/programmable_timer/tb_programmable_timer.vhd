library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_programmable_timer is
end entity tb_programmable_timer;

architecture sim of tb_programmable_timer is
    signal clock_50_tb : std_logic;
    signal key_tb      : std_logic_vector(3 downto 0);
    signal sw_tb       : std_logic_vector(2 downto 0);
    signal hex0_tb     : std_logic_vector(0 to 6);
    signal hex1_tb     : std_logic_vector(0 to 6);
    signal hex2_tb     : std_logic_vector(0 to 6);
    signal ledr_tb     : std_logic_vector(9 downto 0);
begin
    uut : entity work.programmable_timer
        generic map (
            T_SEC => 2
        )
        port map (
            CLOCK_50 => clock_50_tb,
            SW       => sw_tb,
            KEY      => key_tb,
            HEX0     => hex0_tb,
            HEX1     => hex1_tb,
            HEX2     => hex2_tb,
            LEDR     => ledr_tb
        );

    clk_gen : process
    begin
        clock_50_tb <= '0';
        wait for 10 ns;
        clock_50_tb <= '1';
        wait for 10 ns;
    end process clk_gen;

    stimulus : process
    begin
        -- reset, 1 minute on switches
        key_tb <= "1110";
        sw_tb  <= "001";
        wait for 60 ns;

        -- release reset, press KEY(1): load 1:00
        key_tb(0) <= '1';
        key_tb(1) <= '0';
        wait for 60 ns;
        key_tb(1) <= '1';
        wait for 60 ns;

        -- press KEY(2): start countdown
        key_tb(2) <= '0';
        wait for 40 ns;
        key_tb(2) <= '1';

        -- 60 s countdown + 10 s blink, 1 s = 2 cycles = 40 ns
        wait for 3 us;

        -- press KEY(2) at 0:00: should have no effect
        key_tb(2) <= '0';
        wait for 40 ns;
        key_tb(2) <= '1';
        wait for 200 ns;

        wait;
    end process stimulus;
end architecture sim;