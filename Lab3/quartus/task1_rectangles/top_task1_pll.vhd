library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_task1_pll is 
    generic (
        H_DISPLAY : positive := 640;
        H_FP      : positive := 16;
        H_SYNC    : positive := 96;
        H_BP      : positive := 48;
        V_DISPLAY : positive := 480;
        V_FP      : positive := 10;
        V_SYNC    : positive := 2;
        V_BP      : positive := 33;
        CNT_W     : positive := 10
    );

    port (
        CLOCK_50     : in  std_logic;
        KEY          : in  std_logic_vector(3 downto 0);
        VGA_R        : out std_logic_vector(7 downto 0);
        VGA_G        : out std_logic_vector(7 downto 0);
        VGA_B        : out std_logic_vector(7 downto 0);
        VGA_HS       : out std_logic;
        VGA_VS       : out std_logic;
        VGA_BLANK_N  : out std_logic;
        VGA_SYNC_N   : out std_logic;
        VGA_CLK      : out std_logic
    );
end entity top_task1_pll;

architecture rtl of top_task1_pll is

    signal clock_25 : std_logic;
    signal rst_n    : std_logic;
    signal hcount   : unsigned(CNT_W-1 downto 0);
    signal vcount   : unsigned(CNT_W-1 downto 0);
    signal active   : std_logic;
    signal hs_n     : std_logic;
    signal vs_n     : std_logic;
    signal pll_rst  : std_logic;
    signal locked   : std_logic;

    component mypll is
        port (
            refclk   : in  std_logic;
            rst      : in  std_logic;
            outclk_0 : out std_logic;
            outclk_1 : out std_logic;
            locked   : out std_logic
        );
    end component mypll;

begin
    rst_n <= KEY(0) and locked;
    pll_rst <= not KEY(0);

    u_timing : entity work.vga_timing
        generic map (
            H_DISPLAY => H_DISPLAY,
            H_FP      => H_FP,
            H_SYNC    => H_SYNC,
            H_BP      => H_BP,
            V_DISPLAY => V_DISPLAY,
            V_FP      => V_FP,
            V_SYNC    => V_SYNC,
            V_BP      => V_BP,
            CNT_W     => CNT_W
        )

        port map (
            clk    => clock_25,
            rst_n  => rst_n,
            hcount => hcount,
            vcount => vcount,
            active => active,
            hs_n   => hs_n,
            vs_n   => vs_n
        );

    u_pattern : entity work.vga_pattern
        generic map (
            H_DISPLAY => H_DISPLAY,
            V_DISPLAY => V_DISPLAY,
            CNT_W     => CNT_W
        )

        port map (
            hcount => hcount,
            vcount => vcount,
            active => active,
            r      => VGA_R,
            g      => VGA_G,
            b      => VGA_B
        );

    u_mypll : mypll
        port map(
            refclk   => CLOCK_50,
            rst      => pll_rst, 
            outclk_0 => clock_25,
            outclk_1 => VGA_CLK,
            locked   => locked
        );

    sync_reg : process (clock_25, rst_n)
    begin
        if rst_n = '0' then
            VGA_HS <= '1';
            VGA_VS <= '1';
        elsif rising_edge(clock_25) then
            VGA_HS <= hs_n;
            VGA_VS <= vs_n;
        end if;
    end process sync_reg;

    VGA_SYNC_N  <= '0';
    VGA_BLANK_N <= active;
end architecture rtl;
