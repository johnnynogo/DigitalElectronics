library ieee;
use ieee.std_logic_1164.all;

entity hex_to_7seg is 
    port (
        nibble : in std_logic_vector(3 downto 0);
        seg_n  : out std_logic_vector(6 downto 0)
    );
end entity hex_to_7seg;

architecture rtl of hex_to_7seg is
begin
    with nibble select seg_n <= "1000000" when "0000", -- 0x40
                                "1111001" when "0001", -- 0x79
                                "0100100" when "0010", -- 0x24
                                "0110000" when "0011", -- 0x30
                                "0011001" when "0100", -- 0x19
                                "0010010" when "0101", -- 0x12
                                "0000010" when "0110", -- 0x02
                                "1111000" when "0111", -- 0x78
                                "0000000" when "1000", -- 0x00
                                "0010000" when "1001", -- 0x10
                                "0001000" when "1010", -- 0x08
                                "0000011" when "1011", -- 0x03
                                "1000110" when "1100", -- 0x46
                                "0100001" when "1101", -- 0x21
                                "0000110" when "1110", -- 0x06
                                "0001110" when others; -- 0x0E
                          
end architecture rtl;