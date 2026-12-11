library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_task3 is 
    generic (
        H_DISPLAY : positive := 640;
        H_FP      : positive := 16;
        H_SYNC    : positive := 96;
        H_BP      : positive := 48;
        V_DISPLAY : positive := 480;
        V_FP      : positive := 10;
        V_SYNC    : positive := 2;
        V_BP      : positive := 33;
        IMG_W     : positive := 176;
        IMG_H     : positive := 144;
        CNT_W     : positive := 10;
        ADDR_W    : positive := 15
    );

    port (
        CLOCK_50     : in  std_logic;
        KEY          : in  std_logic_vector(3 downto 0);
        SW           : in  std_logic_vector(9 downto 0);
        VGA_R        : out std_logic_vector(7 downto 0);
        VGA_G        : out std_logic_vector(7 downto 0);
        VGA_B        : out std_logic_vector(7 downto 0);
        VGA_HS       : out std_logic;
        VGA_VS       : out std_logic;
        VGA_BLANK_N  : out std_logic;
        VGA_SYNC_N   : out std_logic;
        VGA_CLK      : out std_logic
    );
end entity top_task3;

architecture rtl of top_task3 is

    signal clock_25       : std_logic;
    signal rst_n          : std_logic;
    signal frame_sel      : unsigned (1 downto 0);
    signal hcount         : unsigned(CNT_W-1 downto 0);
    signal vcount         : unsigned(CNT_W-1 downto 0);
    signal active         : std_logic;
    signal hs_n           : std_logic;
    signal vs_n           : std_logic;
    signal pll_rst        : std_logic;
    signal locked         : std_logic;
    signal in_img_d       : std_logic;
    signal rom_aclr       : std_logic;
    signal active_d       : std_logic;
    signal hs_n_d         : std_logic;
    signal vs_n_d         : std_logic;
    signal rom_r          : std_logic_vector(7 downto 0);
    signal rom_g          : std_logic_vector(7 downto 0);
    signal rom_b          : std_logic_vector(7 downto 0);
    signal r1, r2, r3, r4 : std_logic_vector(7 downto 0);
    signal g1, g2, g3, g4 : std_logic_vector(7 downto 0);
    signal b1, b2, b3, b4 : std_logic_vector(7 downto 0);
    signal addr           : std_logic_vector(ADDR_W-1 downto 0);

    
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
    rom_aclr <= not rst_n;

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

    u_reader : entity work.img_reader
        generic map (
            IMG_W     => IMG_W,
            IMG_H     => IMG_H, 
            ADDR_W    => ADDR_W,
            CNT_W     => CNT_W
        )

        port map (
            clk      => clock_25,
            rst_n    => rst_n,
            hcount   => hcount,
            vcount   => vcount,
            addr     => addr,
            in_img_d => in_img_d
        );

    u_mypll : mypll
        port map(
            refclk   => CLOCK_50,
            rst      => pll_rst, 
            outclk_0 => clock_25,
            outclk_1 => VGA_CLK,
            locked   => locked
        );
    
    u_frame : entity work.frame_ctrl
        port map (
            clk       => clock_25,
            rst_n     => rst_n,
            sw        => SW(1 downto 0),
            frame_sel => frame_sel
        );

    u_rom_f1_r : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame1_R.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => r1
        );

    u_rom_f2_r : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame2_R.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => r2
        );

    u_rom_f3_r : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame3_R.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => r3
        );

        u_rom_f4_r : entity work.img_rom_gen
            generic map (
                INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame4_R.mif"
            )
            port map (
                aclr    => rom_aclr,
                address => addr,
                clock   => clock_25,
                rden    => '1',
                q       => r4
            );

    u_rom_f1_g : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame1_G.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => g1
        );
        

    u_rom_f2_g : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame2_G.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => g2
        );

    u_rom_f3_g : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame3_G.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => g3
        );

    u_rom_f4_g : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame4_G.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => g4
        );

    u_rom_f1_b : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame1_B.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => b1
        );

    u_rom_f2_b : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame2_B.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => b2
        );

    u_rom_f3_b : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame3_B.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => b3
        );

    u_rom_f4_b : entity work.img_rom_gen
        generic map (
            INIT_FILE => "../../mif/tulips_rgb444_prog_planar_qcif_frame4_B.mif"
        )
        port map (
            aclr    => rom_aclr,
            address => addr,
            clock   => clock_25,
            rden    => '1',
            q       => b4
        );
    
    rom_r <= r1 when frame_sel = 0 else
         r2 when frame_sel = 1 else
         r3 when frame_sel = 2 else
         r4;
    
    rom_g <= g1 when frame_sel = 0 else
         g2 when frame_sel = 1 else
         g3 when frame_sel = 2 else
         g4;
    
    rom_b <= b1 when frame_sel = 0 else
         b2 when frame_sel = 1 else
         b3 when frame_sel = 2 else
         b4;

    sync_reg : process (clock_25, rst_n)
    begin
        if rst_n = '0' then
            VGA_HS   <= '1';
            VGA_VS   <= '1';
            active_d <= '0'; 
            hs_n_d   <= '1'; 
            vs_n_d   <= '1';
        elsif rising_edge(clock_25) then
            active_d <= active;
            hs_n_d   <= hs_n;
            vs_n_d   <= vs_n;
            VGA_HS   <= hs_n_d;
            VGA_VS   <= vs_n_d;
        end if;
    end process sync_reg;

    VGA_R       <= rom_r when in_img_d = '1' else x"00";
    VGA_G       <= rom_g when in_img_d = '1' else x"00";
    VGA_B       <= rom_b when in_img_d = '1' else x"00";
    VGA_SYNC_N  <= '0';
    VGA_BLANK_N <= active_d;
end architecture rtl;
