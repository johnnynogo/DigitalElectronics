library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_dac is 
    port (
        clk     : in std_logic;
        rst_n   : in std_logic;
        en      : in std_logic;
        value   : in std_logic_vector(7 downto 0);
        pwm_out : out std_logic
    );
end entity pwm_dac;

architecture rtl of pwm_dac is
    signal count : unsigned(7 downto 0);
    signal duty  : unsigned(7 downto 0);
begin
    process(clk, rst_n) is
    begin
        if rst_n = '0' then
            pwm_out <= '0';
            count   <= (others => '0');
            duty    <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                count   <= count + 1;
                if count = 0 then
                    duty    <= unsigned(value);
                end if;
                if count < duty then
                    pwm_out <= '1';
                else
                    pwm_out <= '0';
                end if;
            end if;
        end if;
    end process;
end architecture rtl;