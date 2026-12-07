library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity f0_enable_gen is 
    port (
        clk    : in std_logic;
        rst_n  : in std_logic;
        f0_sel : in std_logic_vector(1 downto 0);
        en     : out std_logic
    );
end entity f0_enable_gen;

architecture rtl of f0_enable_gen is
    signal count : unsigned(9 downto 0);
    signal limit : unsigned(9 downto 0);
begin
    with f0_sel select
        limit <= to_unsigned(124, 10) when "00", 
                 to_unsigned(249, 10) when "01", 
                 to_unsigned(499, 10) when "10", 
                 to_unsigned(999, 10) when others;

    process(clk, rst_n) is
    begin
        if rst_n = '0' then
            count <= (others => '0');
            en    <= '0';
        elsif rising_edge(clk) then
            if count >= limit then
                count <= (others => '0');
                en    <= '1';
            else
                count <= count + 1;
                en    <= '0';
            end if;
        end if;
    end process;
end architecture rtl;