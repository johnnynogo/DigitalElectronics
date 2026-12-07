library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pdm_dac is 
    port (
        clk     : in std_logic;
        rst_n   : in std_logic;
        en      : in std_logic;
        value   : in std_logic_vector(7 downto 0);
        pdm_out : out std_logic
    );
end entity pdm_dac;

architecture rtl of pdm_dac is
    signal acc : unsigned(7 downto 0);
begin
    process(clk, rst_n) is
        variable sum : unsigned(8 downto 0);
    begin
        if rst_n = '0' then
            acc <= (others => '0');
            pdm_out <= '0';
        elsif rising_edge(clk) then
            if en = '1' then
                sum     := resize(acc, 9) + resize(unsigned(value), 9);
                acc     <= sum(7 downto 0);
                pdm_out <= sum(8);
            end if;
        end if;
    end process;
end architecture rtl;