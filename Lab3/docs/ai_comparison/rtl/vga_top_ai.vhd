-- vga_top_ai.vhd
-- AI-generated top level for the DE1-SoC VGA port.
--   CLOCK_50 : 50 MHz board clock (single clock domain)
--   KEY(0)   : reset (active-low button)
--   SW(0)    : pattern select (0 = colour bars, 1 = checkerboard)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_top_ai is
  port (
    CLOCK_50    : in  std_logic;
    KEY         : in  std_logic_vector(0 downto 0);
    SW          : in  std_logic_vector(0 downto 0);
    VGA_CLK     : out std_logic;
    VGA_HS      : out std_logic;
    VGA_VS      : out std_logic;
    VGA_BLANK_N : out std_logic;
    VGA_SYNC_N  : out std_logic;
    VGA_R       : out std_logic_vector(7 downto 0);
    VGA_G       : out std_logic_vector(7 downto 0);
    VGA_B       : out std_logic_vector(7 downto 0)
  );
end entity vga_top_ai;

architecture rtl of vga_top_ai is
  signal rst      : std_logic;
  signal pix_div  : std_logic;
  signal pix_en   : std_logic;

  signal hsync_s, vsync_s, video_on_s : std_logic;
  signal x_s, y_s                     : unsigned(9 downto 0);
  signal r_s, g_s, b_s                : std_logic_vector(7 downto 0);
begin

  rst <= not KEY(0);

  -- divide-by-2: pix_en is high every second 50 MHz cycle
  clk_en : process (CLOCK_50, rst)
  begin
    if rst = '1' then
      pix_div <= '0';
    elsif rising_edge(CLOCK_50) then
      pix_div <= not pix_div;
    end if;
  end process clk_en;

  pix_en <= pix_div;

  u_sync : entity work.vga_sync_ai
    port map (
      clk      => CLOCK_50,
      rst      => rst,
      pix_en   => pix_en,
      hsync    => hsync_s,
      vsync    => vsync_s,
      video_on => video_on_s,
      x        => x_s,
      y        => y_s
    );

  u_pat : entity work.vga_pattern_ai
    port map (
      video_on => video_on_s,
      mode     => SW(0),
      x        => x_s,
      y        => y_s,
      r        => r_s,
      g        => g_s,
      b        => b_s
    );

  -- output registers: colour and sync leave the FPGA on the same edge
  out_reg : process (CLOCK_50, rst)
  begin
    if rst = '1' then
      VGA_HS      <= '1';
      VGA_VS      <= '1';
      VGA_BLANK_N <= '0';
      VGA_R       <= (others => '0');
      VGA_G       <= (others => '0');
      VGA_B       <= (others => '0');
    elsif rising_edge(CLOCK_50) then
      VGA_HS      <= hsync_s;
      VGA_VS      <= vsync_s;
      VGA_BLANK_N <= video_on_s;
      VGA_R       <= r_s;
      VGA_G       <= g_s;
      VGA_B       <= b_s;
    end if;
  end process out_reg;

  VGA_SYNC_N <= '0';         -- sync-on-green not used
  VGA_CLK    <= pix_div;     -- 25 MHz to the ADV7123

end architecture rtl;
