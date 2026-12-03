library ieee;
use ieee.std_logic_1164.all;

entity tb_timer_power is
end entity tb_timer_power;

architecture sim of tb_timer_power is
    constant RUN_SYSTEM : boolean := false;  -- false = idle (loaded), true = running

    signal clock_50_tb : std_logic;
    signal key_tb      : std_logic_vector(3 downto 0);
    signal sw_tb       : std_logic_vector(2 downto 0);
    signal hex0_tb     : std_logic_vector(0 to 6);
    signal hex1_tb     : std_logic_vector(0 to 6);
    signal hex2_tb     : std_logic_vector(0 to 6);
    signal ledr_tb     : std_logic_vector(9 downto 0);
begin
    uut : entity work.programmable_timer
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

        -- running scenario only: press KEY(2) to start
        if RUN_SYSTEM then
            key_tb(2) <= '0';
            wait for 40 ns;
            key_tb(2) <= '1';
        end if;

        wait;
    end process stimulus;
end architecture sim;