library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity img_reader is
    generic (
        IMG_W  : positive := 176;
        IMG_H  : positive := 144;
        CNT_W  : positive := 10;
        ADDR_W : positive := 15
    );

    port (
        clk      : in std_logic;
        rst_n    : in std_logic;
        hcount   : in unsigned(CNT_W-1 downto 0);
        vcount   : in unsigned(CNT_W-1 downto 0);
        addr     : out std_logic_vector(ADDR_W-1 downto 0);
        in_img_d : out std_logic
    );
end entity img_reader;

architecture rtl of img_reader is
    signal in_img   : std_logic;
    signal addr_cnt : unsigned(ADDR_W-1 downto 0);
begin
    in_img <= '1' when (hcount < IMG_W and vcount < IMG_H) else '0';

    process (clk, rst_n)
    begin
        if rst_n = '0' then
            addr_cnt <= (others => '0');
            in_img_d <= '0';
        elsif rising_edge(clk) then
            in_img_d <= in_img;
            if vcount >= IMG_H then
                addr_cnt <= (others => '0');
            elsif in_img = '1' then
                addr_cnt <= addr_cnt + 1;
            end if;
        end if;
    end process;

    addr <= std_logic_vector(addr_cnt);
end architecture rtl;