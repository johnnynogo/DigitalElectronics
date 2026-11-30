-- vga_pattern_ai.vhd
-- AI-generated pattern generator (combinational).
--   mode = '0' : 8 vertical colour bars, 80 px wide
--   mode = '1' : 32x32 px black/white checkerboard
-- Output is black when video_on = '0'.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_pattern_ai is
  port (
    video_on : in  std_logic;
    mode     : in  std_logic;
    x        : in  unsigned(9 downto 0);
    y        : in  unsigned(9 downto 0);
    r        : out std_logic_vector(7 downto 0);
    g        : out std_logic_vector(7 downto 0);
    b        : out std_logic_vector(7 downto 0)
  );
end entity vga_pattern_ai;

architecture rtl of vga_pattern_ai is
begin

  process (video_on, mode, x, y)
    variable bar : natural range 0 to 15;
    variable sq  : std_logic;
  begin
    r <= (others => '0');
    g <= (others => '0');
    b <= (others => '0');

    if video_on = '1' then
      if mode = '0' then
        bar := to_integer(x) / 80;            -- 0..7 in the visible area
        case bar is
          when 0      => r <= x"FF"; g <= x"FF"; b <= x"FF";  -- white
          when 1      => r <= x"FF"; g <= x"FF"; b <= x"00";  -- yellow
          when 2      => r <= x"00"; g <= x"FF"; b <= x"FF";  -- cyan
          when 3      => r <= x"00"; g <= x"FF"; b <= x"00";  -- green
          when 4      => r <= x"FF"; g <= x"00"; b <= x"FF";  -- magenta
          when 5      => r <= x"FF"; g <= x"00"; b <= x"00";  -- red
          when 6      => r <= x"00"; g <= x"00"; b <= x"FF";  -- blue
          when others => null;                                -- black
        end case;
      else
        sq := x(5) xor y(5);
        r  <= (others => sq);
        g  <= (others => sq);
        b  <= (others => sq);
      end if;
    end if;
  end process;

end architecture rtl;
