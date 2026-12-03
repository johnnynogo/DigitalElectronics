library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity programmable_timer is
      generic (T_SEC : integer := 50_000_000);
    port (
      CLOCK_50  : in std_logic;
      SW        : in std_logic_vector(2 downto 0);
      KEY       : in std_logic_vector(3 downto 0);
      HEX0      : out std_logic_vector(0 to 6);
      HEX1      : out std_logic_vector(0 to 6);
      HEX2      : out std_logic_vector(0 to 6);
      LEDR      : out std_logic_vector(9 downto 0)
    );
end entity programmable_timer;

architecture rtl of programmable_timer is

    signal load         : std_logic;
    signal start        : std_logic;
    signal reached_zero : std_logic;
    signal all_zero     : std_logic;
    signal tick         : std_logic;
    signal run          : std_logic;
    signal minutes_zero : std_logic;
    signal units_zero   : std_logic;
    signal tens_zero    : std_logic;
    signal en_minutes   : std_logic;
    signal en_units     : std_logic;
    signal en_tens      : std_logic;
    signal blink        : std_logic;
    signal blink_end    : std_logic;
    signal prescale_clr : std_logic;
    signal prescale_en  : std_logic;
    signal run_set      : std_logic;
    signal units_wrap   : std_logic;
    signal tens_wrap    : std_logic;
    signal en_blink     : std_logic;
    signal blink_at_9   : std_logic;
    signal min_digit    : std_logic_vector(3 downto 0);
		signal tens_digit   : std_logic_vector(3 downto 0);
		signal units_digit  : std_logic_vector(3 downto 0);
    signal minutes      : unsigned(2 downto 0);
    signal s_units      : unsigned(3 downto 0);
    signal s_tens       : unsigned(2 downto 0);
    signal prescale_cnt : unsigned(25 downto 0);
    signal blink_cnt    : unsigned(3 downto 0);
    constant SEC_LIMIT  : unsigned(25 downto 0) := to_unsigned(T_SEC - 1, 26);
    constant NINE       : unsigned(3 downto 0) := to_unsigned(9, 4);
    constant FIVE       : unsigned(2 downto 0) := to_unsigned(5, 3);
    constant ZERO4      : unsigned(3 downto 0) := (others => '0');
    constant ZERO3      : unsigned(2 downto 0) := (others => '0');
    constant ZERO26     : unsigned(25 downto 0) := (others => '0');
    
begin
  sync_k1 : entity work.se_detector
      port map (
          CLK      => CLOCK_50,
          RST_n    => KEY(0),
          Button_n => KEY(1),
          Level    => load,
          Pulse    => open
      );
  
  sync_k2 : entity  work.se_detector
      port map (
          CLK      => CLOCK_50,
          RST_n    => KEY(0),
          Button_n => KEY(2),
          Level    => open,
          Pulse    => start 
      );
  
  prescaler_cnt : entity work.nbitsynchcnt
		  generic map (N => 26)
      port map (
          CLK       => CLOCK_50,
          RST_n     => KEY(0),
          Clear     => prescale_clr,
          Enable    => prescale_en,
          UDn       => '1',
          Count_val => prescale_cnt,
          Init_val  => ZERO26,
          Load      => '0'
      );
  
  prescaler_cmp : entity work.ucmp
  		generic map (N => 26)
      port map (
          A  => prescale_cnt,
          B  => SEC_LIMIT,
          LT => open,
          EQ => tick,
          GT => open
      );
  
  minutes_cnt : entity work.nbitsynchcnt
		  generic map (N => 3)
      port map (
          CLK       => CLOCK_50,
          RST_n     => KEY(0),
          Clear     => '0',
          Enable    => en_minutes,
          UDn       => '0',
          Count_val => minutes,
          Init_val  => unsigned(SW),
          Load      => load
      );
  
  units_cnt : entity work.nbitsynchcnt
		  generic map (N => 4)
      port map (
          CLK       => CLOCK_50,
          RST_n     => KEY(0),
          Clear     => load,
          Enable    => en_units,
          UDn       => '0',
          Count_val => s_units,
          Init_val  => NINE,
          Load      => units_wrap
      );
  
  tens_cnt : entity work.nbitsynchcnt
		  generic map (N => 3)
      port map (
          CLK       => CLOCK_50,
          RST_n     => KEY(0),
          Clear     => load,
          Enable    => en_tens,
          UDn       => '0',
          Count_val => s_tens,
          Init_val  => FIVE,
          Load      => tens_wrap
      );
  
  minutes_cmp : entity work.ucmp
		  generic map (N => 3)
      port map (
          A  => minutes,
          B  => ZERO3,
          LT => open,
          EQ => minutes_zero,
          GT => open
      );
  
  units_cmp : entity work.ucmp
		  generic map (N => 4)
      port map (
          A  => s_units,
          B  => ZERO4,
          LT => open,
          EQ => units_zero,
          GT => open
      );
  
  tens_cmp : entity work.ucmp
		  generic map (N => 3)
      port map (
          A  => s_tens,
          B  => ZERO3,
          LT => open,
          EQ => tens_zero,
          GT => open
      );
  
  run_flag : entity work.sr_flag
      port map (
          CLK   => CLOCK_50,
          RST_n => KEY(0),
          set   => run_set,
          clear => all_zero,
          q     => run
      );
  
  blink_flag : entity work.sr_flag
      port map (
          CLK   => CLOCK_50,
          RST_n => KEY(0),
          set   => reached_zero,
          clear => blink_end,
          q     => blink
      );
  
  u_blink_cnt : entity work.nbitsynchcnt
		  generic map (N => 4)
      port map (
          CLK       => CLOCK_50,
          RST_n     => KEY(0),
          Clear     => reached_zero,
          Enable    => en_blink,
          UDn       => '1',
          Count_val => blink_cnt,
          Init_val  => ZERO4,
          Load      => '0'
      );
  
  blink_cmp : entity work.ucmp
		  generic map (N => 4)
      port map (
          A  => blink_cnt,
          B  => NINE,
          LT => open,
          EQ => blink_at_9,
          GT => open
      );
  
  hex0_ssd : entity work.ssd
      port map(
          SW   => units_digit,
          HEX0 => HEX0
      );
  
  hex1_ssd : entity work.ssd
      port map(
          SW   => tens_digit,
          HEX0 => HEX1
      );
  
  hex2_ssd : entity work.ssd
      port map (
          SW   => min_digit,
          HEX0 => HEX2
      );

  all_zero         <=	minutes_zero and tens_zero and units_zero;
  reached_zero     <=	run and all_zero;
  run_set          <= start and not all_zero;
  prescale_clr     <=	tick or start;
  prescale_en      <=	run or blink;
  en_units         <=	tick and run;
  en_tens          <=	en_units and units_zero;
  en_minutes       <=	en_tens and tens_zero;
  units_wrap       <=	en_units and units_zero;
  tens_wrap        <=	en_tens and tens_zero;
  en_blink         <=	tick and blink;
  blink_end        <=	tick and blink_at_9;
  units_digit      <=	std_logic_vector(s_units);
  tens_digit       <=	std_logic_vector('0' & s_tens);
  min_digit        <=	std_logic_vector('0' & minutes);
  LEDR(0)          <=	blink and not blink_cnt(0);
  LEDR(9 downto 1) <=	(others => '0');
end architecture rtl;