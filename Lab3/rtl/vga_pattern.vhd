library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_pattern is
    generic (
        H_DISPLAY : positive := 640;
        V_DISPLAY : positive := 480;
        CNT_W     : positive := 10
    );

    port (
        hcount : in unsigned(CNT_W-1 downto 0);
        vcount : in unsigned(CNT_W-1 downto 0);
        active : in std_logic;
        r      : out std_logic_vector(7 downto 0);
        g      : out std_logic_vector(7 downto 0);
        b      : out std_logic_vector(7 downto 0)
    );
end entity vga_pattern;

architecture rtl of vga_pattern is
    constant H_MID : natural := H_DISPLAY / 2;
    constant V_MID : natural := V_DISPLAY / 2;
    signal right   : std_logic;
    signal bottom  : std_logic;
begin
    right  <= '1' when hcount >= H_MID else '0';
    bottom <= '1' when vcount >= V_MID else '0';
    
    r <= x"FF" when (active = '1' and ((right = '0' and bottom = '0') or 
                     (right = '1' and bottom = '1'))) else x"00";

    g <= x"FF" when (active = '1' and ((right = '1' and bottom = '0') or 
                     (right = '1' and bottom = '1'))) else x"00";

    b <= x"FF" when (active = '1' and ((right = '0' and bottom = '1') or 
                     (right = '1' and bottom = '1'))) else x"00";
end architecture rtl;