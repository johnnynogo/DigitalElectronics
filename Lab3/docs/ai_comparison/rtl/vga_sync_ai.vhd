-- vga_sync_ai.vhd
-- AI-generated VGA timing generator (640x480 @ 60 Hz by default).
-- All counters run on clk (50 MHz) and advance when pix_en = '1' (25 MHz rate).
-- Outputs are registered: hsync, vsync, video_on, x, y are all aligned.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_sync_ai is
  generic (
    H_VISIBLE : natural := 640;
    H_FP      : natural := 16;
    H_SYNC    : natural := 96;
    H_BP      : natural := 48;
    V_VISIBLE : natural := 480;
    V_FP      : natural := 10;
    V_SYNC    : natural := 2;
    V_BP      : natural := 33
  );
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;                       -- async, active high
    pix_en   : in  std_logic;                       -- 1-cycle pulse per pixel
    hsync    : out std_logic;                       -- active low
    vsync    : out std_logic;                       -- active low
    video_on : out std_logic;
    x        : out unsigned(9 downto 0);
    y        : out unsigned(9 downto 0)
  );
end entity vga_sync_ai;

architecture rtl of vga_sync_ai is
  constant H_TOTAL : natural := H_VISIBLE + H_FP + H_SYNC + H_BP;
  constant V_TOTAL : natural := V_VISIBLE + V_FP + V_SYNC + V_BP;

  signal h_cnt : unsigned(9 downto 0);
  signal v_cnt : unsigned(9 downto 0);
begin

  -- horizontal / vertical counters
  counters : process (clk, rst)
  begin
    if rst = '1' then
      h_cnt <= (others => '0');
      v_cnt <= (others => '0');
    elsif rising_edge(clk) then
      if pix_en = '1' then
        if h_cnt = H_TOTAL - 1 then
          h_cnt <= (others => '0');
          if v_cnt = V_TOTAL - 1 then
            v_cnt <= (others => '0');
          else
            v_cnt <= v_cnt + 1;
          end if;
        else
          h_cnt <= h_cnt + 1;
        end if;
      end if;
    end if;
  end process counters;

  -- registered decode of the counter values
  decode : process (clk, rst)
  begin
    if rst = '1' then
      hsync    <= '1';
      vsync    <= '1';
      video_on <= '0';
      x        <= (others => '0');
      y        <= (others => '0');
    elsif rising_edge(clk) then
      if h_cnt >= H_VISIBLE + H_FP and h_cnt < H_VISIBLE + H_FP + H_SYNC then
        hsync <= '0';
      else
        hsync <= '1';
      end if;

      if v_cnt >= V_VISIBLE + V_FP and v_cnt < V_VISIBLE + V_FP + V_SYNC then
        vsync <= '0';
      else
        vsync <= '1';
      end if;

      if h_cnt < H_VISIBLE and v_cnt < V_VISIBLE then
        video_on <= '1';
      else
        video_on <= '0';
      end if;

      x <= h_cnt;
      y <= v_cnt;
    end if;
  end process decode;

end architecture rtl;
