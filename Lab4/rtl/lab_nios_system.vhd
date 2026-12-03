library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lab_nios_system is
    port (
        CLOCK_50 : in std_logic;
        KEY      : in std_logic_vector (3 downto 0);
        SW       : in std_logic_vector (7 downto 0);
        HEX4     : out std_logic_vector (0 to 6);
        HEX5     : out std_logic_vector (0 to 6);
        LEDR     : out std_logic_vector (7 downto 0)
    );
end entity lab_nios_system;

architecture rtl of lab_nios_system is

    component lab_nios_processor is
        port (
            clk_clk         : in std_logic;
            reset_reset_n   : in std_logic;
            keys_export     : in std_logic_vector(1 downto 0);
            switches_export : in std_logic_vector(7 downto 0);
            leds_export     : out std_logic_vector(7 downto 0);
            hex4_export     : out std_logic_vector(6 downto 0);
            hex5_export     : out std_logic_vector(6 downto 0)
        );
    end component lab_nios_processor;

begin

    u_nios : lab_nios_processor
        port map (
            clk_clk         => CLOCK_50,
            reset_reset_n   => KEY(0),
            keys_export     => KEY(3 downto 2),
            switches_export => SW,
            leds_export     => LEDR,
            hex4_export(0)  => HEX4(0 ),
            hex4_export(1)  => HEX4(1),
            hex4_export(2)  => HEX4(2),
            hex4_export(3)  => HEX4(3),
            hex4_export(4)  => HEX4(4),
            hex4_export(5)  => HEX4(5),
            hex4_export(6)  => HEX4(6),
            hex5_export(0)  => HEX5(0),
            hex5_export(1)  => HEX5(1),
            hex5_export(2)  => HEX5(2),
            hex5_export(3)  => HEX5(3),
            hex5_export(4)  => HEX5(4),
            hex5_export(5)  => HEX5(5),
            hex5_export(6)  => HEX5(6)
        );

end architecture rtl;
