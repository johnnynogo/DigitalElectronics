-- tb_vga_top_ai.vhd
-- AI-generated self-checking testbench for vga_top_ai.
-- Checks (in 50 MHz clock cycles, 1 pixel = 2 cycles):
--   HSYNC period 1600, low width 192
--   VSYNC period 840000, low width 3200 (2 lines)
--   640 visible pixels per active line, RGB = 0 while blanked
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_vga_top_ai is
end entity tb_vga_top_ai;

architecture sim of tb_vga_top_ai is
  constant T_CLK : time := 20 ns;

  signal clk     : std_logic := '0';
  signal key     : std_logic_vector(0 downto 0) := "0";
  signal sw      : std_logic_vector(0 downto 0) := "0";
  signal vga_clk, hs, vs, blank_n, sync_n : std_logic;
  signal r, g, b : std_logic_vector(7 downto 0);

  signal done    : boolean := false;
  signal errors  : natural := 0;
  signal err_h, err_v, err_p, err_c : natural := 0;
begin

  clk <= not clk after T_CLK / 2 when not done;

  dut : entity work.vga_top_ai
    port map (
      CLOCK_50    => clk,
      KEY         => key,
      SW          => sw,
      VGA_CLK     => vga_clk,
      VGA_HS      => hs,
      VGA_VS      => vs,
      VGA_BLANK_N => blank_n,
      VGA_SYNC_N  => sync_n,
      VGA_R       => r,
      VGA_G       => g,
      VGA_B       => b
    );

  -- stimulus
  stim : process
  begin
    key <= "0";
    wait for 5 * T_CLK;
    key <= "1";
    wait for 20 ms;                -- > 1 frame with bars
    sw  <= "1";
    wait for 17 ms;                -- 1 frame with checkerboard
    done <= true;
    wait;
  end process stim;

  -- HSYNC period and width
  chk_h : process
    variable t_fall, t_rise, t_prev : time := 0 ns;
    variable n : natural := 0;
  begin
    wait until falling_edge(hs);
    t_prev := now;
    loop
      wait until rising_edge(hs) or done;
      exit when done;
      t_rise := now;
      if t_rise - t_prev /= 192 * T_CLK then
        report "HSYNC low width = " & time'image(t_rise - t_prev) severity error;
        err_h <= err_h + 1;
      end if;
      wait until falling_edge(hs) or done;
      exit when done;
      t_fall := now;
      if t_fall - t_prev /= 1600 * T_CLK then
        report "HSYNC period = " & time'image(t_fall - t_prev) severity error;
        err_h <= err_h + 1;
      end if;
      t_prev := t_fall;
      n := n + 1;
    end loop;
    report "HSYNC: checked " & integer'image(n) & " lines";
    wait;
  end process chk_h;

  -- VSYNC period and width
  chk_v : process
    variable t_prev : time := 0 ns;
    variable n : natural := 0;
  begin
    wait until falling_edge(vs);
    t_prev := now;
    loop
      wait until rising_edge(vs) or done;
      exit when done;
      if now - t_prev /= 3200 * T_CLK then
        report "VSYNC low width = " & time'image(now - t_prev) severity error;
        err_v <= err_v + 1;
      end if;
      wait until falling_edge(vs) or done;
      exit when done;
      if now - t_prev /= 840000 * T_CLK then
        report "VSYNC period = " & time'image(now - t_prev) severity error;
        err_v <= err_v + 1;
      end if;
      t_prev := now;
      n := n + 1;
    end loop;
    report "VSYNC: checked " & integer'image(n) & " frames";
    wait;
  end process chk_v;

  -- visible pixels per line (counted on VGA_CLK rising edges) and blanking
  chk_p : process (vga_clk)
    variable cnt  : natural := 0;
    variable prev : std_logic := '0';
  begin
    if rising_edge(vga_clk) and key(0) = '1' then
      if blank_n = '1' then
        cnt := cnt + 1;
      elsif prev = '1' then
        if cnt /= 640 then
          report "visible pixels in line = " & integer'image(cnt) severity error;
          err_p <= err_p + 1;
        end if;
        cnt := 0;
      end if;
      if blank_n = '0' and (r /= x"00" or g /= x"00" or b /= x"00") then
        report "RGB not black during blanking" severity error;
        err_c <= err_c + 1;
      end if;
      prev := blank_n;
    end if;
  end process chk_p;

  -- final report
  summary : process
  begin
    wait until done;
    wait for 1 ns;
    if err_h + err_v + err_p + err_c = 0 then
      report "TEST PASSED" severity note;
    else
      report "TEST FAILED: " & integer'image(err_h + err_v + err_p + err_c)
             & " errors" severity error;
    end if;
    wait;
  end process summary;

end architecture sim;