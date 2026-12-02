library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity frame_ctrl is
    generic (
        BASE_COUNT : positive := 100000
    );

    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        sw        : in  std_logic_vector(1 downto 0);
        frame_sel : out unsigned(1 downto 0)
    );
end entity frame_ctrl;

architecture rtl of frame_ctrl is
    signal frame_sel_sig : unsigned( 1 downto 0);
    signal frame_cnt     : unsigned(22 downto 0);
    signal wrap_value    : unsigned(22 downto 0);
begin
    wrap_value <= to_unsigned( 5 * BASE_COUNT - 1, 23) when sw = "00" else
                  to_unsigned(10 * BASE_COUNT - 1, 23) when sw = "01" else
                  to_unsigned(20 * BASE_COUNT - 1, 23) when sw = "10" else
                  to_unsigned(50 * BASE_COUNT - 1, 23);

    process (clk, rst_n) is
    begin
        if rst_n = '0' then
            frame_sel_sig <= (others => '0');
            frame_cnt     <= (others => '0');
        elsif rising_edge(clk) then
            if frame_cnt >= wrap_value then
                frame_cnt     <= (others => '0');
                frame_sel_sig <= frame_sel_sig + 1;
            else
                frame_cnt <= frame_cnt + 1;
            end if;
        end if;
    end process;

    frame_sel <= frame_sel_sig;
end architecture rtl;
