-- =============================================================================
-- neon_duel.vhd
-- TOP-LEVEL PL NEON DUEL. Dimasukkan ke Block Design via "Add Module".
-- Clock : FCLK_CLK0 (100 MHz) | Reset : peripheral_aresetn (aktif-low)
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.duel_pkg.all;

entity neon_duel is
    generic (
        CLK_HZ : positive := 100_000_000            -- HARUS sama dengan FCLK_CLK0
    );
    port (
        clk       : in  std_logic;
        rstn      : in  std_logic;
        btn       : in  std_logic_vector(3 downto 0);
        sw        : in  std_logic_vector(3 downto 0);
        led       : out std_logic_vector(3 downto 0);
        led6_r    : out std_logic;
        led6_g    : out std_logic;
        led6_b    : out std_logic;
        ps_cmd    : in  std_logic_vector(31 downto 0);
        ps_ram    : out std_logic_vector(31 downto 0);
        ps_status : out std_logic_vector(31 downto 0);
        ps_info   : out std_logic_vector(31 downto 0)
    );
end entity neon_duel;

architecture structural of neon_duel is
    signal rst       : std_logic;
    signal sw_s0     : std_logic_vector(3 downto 0) := (others => '0');
    signal sw_s      : std_logic_vector(3 downto 0) := (others => '0');
    signal cmd_prev  : std_logic_vector(5 downto 0) := (others => '0');
    signal btn_p     : std_logic_vector(3 downto 0);

    signal ps_start_p, ps_p1l_p, ps_p1r_p, ps_p2l_p, ps_p2r_p : std_logic;
    signal p1_left_p, p1_right_p, p2_left_p, p2_right_p, start_p : std_logic;
    signal bot_en, bot_hard, turbo, pause : std_logic;
    signal ai_depth  : unsigned(2 downto 0);

    signal tick      : std_logic;
    signal ai_start, ai_done : std_logic;
    signal ai_turn   : std_logic_vector(1 downto 0);
    signal ai_addr   : std_logic_vector(9 downto 0);

    signal mem_we    : std_logic;
    signal mem_waddr, mem_raddr, ram_raddr : std_logic_vector(9 downto 0);
    signal mem_wdata, ram_dout : std_logic_vector(1 downto 0);
    signal rd_sel    : std_logic_vector(1 downto 0);

    signal p1x, p1y, p2x, p2y : unsigned(4 downto 0);
    signal p2dir     : unsigned(1 downto 0);
    signal score1, score2 : unsigned(1 downto 0);
    signal phase     : std_logic_vector(2 downto 0);
    signal result    : std_logic_vector(1 downto 0);
    signal speed_lvl : unsigned(2 downto 0);
    signal move_cnt  : unsigned(15 downto 0);
begin

    rst <= not rstn;

    -- ===================== sinkronisasi switch & tepi perintah PS =====================
    process(clk)
    begin
        if rising_edge(clk) then
            sw_s0    <= sw;
            sw_s     <= sw_s0;
            cmd_prev <= ps_cmd(15 downto 10);
        end if;
    end process;

    ps_start_p <= ps_cmd(10) and not cmd_prev(0);
    ps_p1l_p   <= ps_cmd(12) and not cmd_prev(2);
    ps_p1r_p   <= ps_cmd(13) and not cmd_prev(3);
    ps_p2l_p   <= ps_cmd(14) and not cmd_prev(4);
    ps_p2r_p   <= ps_cmd(15) and not cmd_prev(5);

    -- ===================== 4 tombol (for-generate) =====================
    gen_btn : for i in 0 to 3 generate
        u_btn : entity work.btn_conditioner
            generic map (CLK_HZ => CLK_HZ)
            port map (clk => clk, btn_in => btn(i), level_o => open, pulse_o => btn_p(i));
    end generate gen_btn;

    p1_left_p  <= btn_p(3) or ps_p1l_p;
    p1_right_p <= btn_p(2) or ps_p1r_p;
    p2_left_p  <= btn_p(1) or ps_p2l_p;
    p2_right_p <= btn_p(0) or ps_p2r_p;
    start_p    <= ps_start_p or btn_p(0) or btn_p(1) or btn_p(2) or btn_p(3);

    bot_en   <= sw_s(0);
    bot_hard <= sw_s(1);
    turbo    <= sw_s(2);
    pause    <= sw_s(3) or ps_cmd(11);
    ai_depth <= "111" when bot_hard = '1' else "010";

    -- ===================== komponen =====================
    u_timer : entity work.speed_timer
        generic map (CLK_HZ => CLK_HZ)
        port map (clk => clk, rst => rst, turbo => turbo, level => speed_lvl, tick => tick);

    u_ctrl : entity work.duel_controller
        generic map (CLK_HZ => CLK_HZ)
        port map (
            clk => clk, rst => rst, tick => tick, start_p => start_p, pause => pause,
            bot_en => bot_en,
            p1_left_p => p1_left_p, p1_right_p => p1_right_p,
            p2_left_p => p2_left_p, p2_right_p => p2_right_p,
            ai_start => ai_start, ai_done => ai_done, ai_turn => ai_turn,
            mem_we => mem_we, mem_waddr => mem_waddr, mem_wdata => mem_wdata,
            mem_raddr => mem_raddr, mem_rdata => ram_dout, rd_sel => rd_sel,
            p1x => p1x, p1y => p1y, p2x => p2x, p2y => p2y, p2dir => p2dir,
            score1 => score1, score2 => score2, phase => phase, result => result,
            speed_lvl => speed_lvl, move_cnt => move_cnt
        );

    u_ai : entity work.ai_bot
        port map (
            clk => clk, rst => rst, start => ai_start, depth => ai_depth,
            x_i => p2x, y_i => p2y, dir_i => p2dir,
            mem_addr => ai_addr, mem_data => ram_dout,
            done => ai_done, turn_o => ai_turn
        );

    -- port baca BRAM dipakai bergantian: FSM, bot, atau PS
    ram_raddr <= mem_raddr when rd_sel = "01" else
                 ai_addr   when rd_sel = "10" else
                 ps_cmd(9 downto 0);

    u_ram : entity work.arena_ram
        generic map (ADDR_W => 10, DATA_W => 2)
        port map (clk => clk, we => mem_we, waddr => mem_waddr, din => mem_wdata,
                  raddr => ram_raddr, dout => ram_dout);

    u_rgb : entity work.rgb_status
        generic map (CLK_HZ => CLK_HZ)
        port map (clk => clk, rst => rst, phase => phase, result => result,
                  r => led6_r, g => led6_g, b => led6_b);

    -- ===================== output ke PS & LED =====================
    ps_ram(31 downto 2) <= (others => '0');
    ps_ram(1 downto 0)  <= ram_dout;

    ps_status <= std_logic_vector(speed_lvl) & result & phase &
                 std_logic_vector(score2) & std_logic_vector(score1) &
                 std_logic_vector(p2y) & std_logic_vector(p2x) &
                 std_logic_vector(p1y) & std_logic_vector(p1x);

    ps_info(15 downto 0)  <= std_logic_vector(move_cnt);
    ps_info(16)           <= bot_en;
    ps_info(17)           <= bot_hard;
    ps_info(18)           <= turbo;
    ps_info(19)           <= pause;
    ps_info(31 downto 20) <= (others => '0');

    led <= std_logic_vector(score2) & std_logic_vector(score1);   -- LD1-0 = P1, LD3-2 = P2

end architecture structural;
