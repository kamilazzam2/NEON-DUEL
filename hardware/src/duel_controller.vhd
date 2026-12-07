-- =============================================================================
-- duel_controller.vhd
-- FSM game NEON DUEL: judul, clear arena, spawn, langkah, tabrakan, skor, ronde
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.duel_pkg.all;

entity duel_controller is
    generic (
        CLK_HZ : positive := 100_000_000
    );
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        tick       : in  std_logic;
        start_p    : in  std_logic;
        pause      : in  std_logic;
        bot_en     : in  std_logic;
        p1_left_p  : in  std_logic;
        p1_right_p : in  std_logic;
        p2_left_p  : in  std_logic;
        p2_right_p : in  std_logic;
        -- bot AI
        ai_start   : out std_logic;
        ai_done    : in  std_logic;
        ai_turn    : in  std_logic_vector(1 downto 0);
        -- memori arena
        mem_we     : out std_logic;
        mem_waddr  : out std_logic_vector(9 downto 0);
        mem_wdata  : out std_logic_vector(1 downto 0);
        mem_raddr  : out std_logic_vector(9 downto 0);
        mem_rdata  : in  std_logic_vector(1 downto 0);
        rd_sel     : out std_logic_vector(1 downto 0);  -- 00 PS, 01 FSM, 10 bot
        -- status
        p1x, p1y   : out unsigned(4 downto 0);
        p2x, p2y   : out unsigned(4 downto 0);
        p2dir      : out unsigned(1 downto 0);
        score1     : out unsigned(1 downto 0);
        score2     : out unsigned(1 downto 0);
        phase      : out std_logic_vector(2 downto 0);
        result     : out std_logic_vector(1 downto 0);
        speed_lvl  : out unsigned(2 downto 0);
        move_cnt   : out unsigned(15 downto 0)
    );
end entity duel_controller;

architecture behavioral of duel_controller is
    type state_t is (S_TITLE, S_CLEAR, S_SPAWN1, S_SPAWN2, S_PLAY,
                     S_AI_START, S_AI_WAIT, S_MOVE, S_RD1, S_RD2, S_CHK2,
                     S_WR1, S_WR2, S_RESOLVE, S_ROUND_OVER, S_MATCH_OVER);
    signal state : state_t := S_TITLE;

    constant ROUND_DELAY : natural := 2 * CLK_HZ;            -- jeda 2 detik

    -- status pemain
    signal p1x_r, p1y_r, p2x_r, p2y_r : unsigned(4 downto 0) := (others => '0');
    signal p1d, p2d       : unsigned(1 downto 0) := (others => '0');
    signal p1_pend        : std_logic_vector(1 downto 0) := TURN_NONE;
    signal p2_pend        : std_logic_vector(1 downto 0) := TURN_NONE;
    -- hasil move_logic
    signal m1d, m2d       : unsigned(1 downto 0);
    signal m1x, m1y, m2x, m2y : unsigned(4 downto 0);
    signal m1w, m2w       : std_logic;
    -- kotak tujuan (diregister)
    signal n1x, n1y, n2x, n2y : unsigned(4 downto 0) := (others => '0');
    signal w1, w2         : std_logic := '0';
    signal crash1, crash2 : std_logic := '0';
    -- skor & lainnya
    signal s1, s2         : unsigned(1 downto 0) := (others => '0');
    signal res            : std_logic_vector(1 downto 0) := "00";
    signal spd            : unsigned(2 downto 0) := (others => '0');
    signal mcnt           : unsigned(15 downto 0) := (others => '0');
    signal clr            : unsigned(9 downto 0) := (others => '0');
    signal wait_cnt       : natural range 0 to ROUND_DELAY := 0;
begin

    -- ======== dua move_logic bekerja paralel untuk P1 & P2 ========
    u_ml1 : entity work.move_logic
        port map (x_i => p1x_r, y_i => p1y_r, dir_i => p1d, turn_i => p1_pend,
                  dir_o => m1d, x_o => m1x, y_o => m1y, wall_o => m1w);

    u_ml2 : entity work.move_logic
        port map (x_i => p2x_r, y_i => p2y_r, dir_i => p2d, turn_i => p2_pend,
                  dir_o => m2d, x_o => m2x, y_o => m2y, wall_o => m2w);

    -- ======== output (dataflow dari state) ========
    ai_start  <= '1' when state = S_AI_START else '0';

    mem_we    <= '1' when state = S_CLEAR or state = S_SPAWN1 or state = S_SPAWN2
                          or (state = S_WR1 and crash1 = '0')
                          or (state = S_WR2 and crash2 = '0') else '0';

    mem_waddr <= std_logic_vector(clr)    when state = S_CLEAR  else
                 cell_addr(p1x_r, p1y_r)  when state = S_SPAWN1 else
                 cell_addr(p2x_r, p2y_r)  when state = S_SPAWN2 else
                 cell_addr(n1x, n1y)      when state = S_WR1    else
                 cell_addr(n2x, n2y);

    mem_wdata <= CELL_EMPTY when state = S_CLEAR else
                 CELL_P1    when state = S_SPAWN1 or state = S_WR1 else
                 CELL_P2;

    mem_raddr <= cell_addr(n1x, n1y) when state = S_RD1 else cell_addr(n2x, n2y);

    rd_sel    <= "10" when state = S_AI_START or state = S_AI_WAIT else
                 "01" when state = S_RD1 or state = S_RD2 else
                 "00";

    phase     <= "000" when state = S_TITLE else
                 "001" when state = S_CLEAR or state = S_SPAWN1 or state = S_SPAWN2 else
                 "011" when state = S_ROUND_OVER else
                 "100" when state = S_MATCH_OVER else
                 "010";

    p1x <= p1x_r;  p1y <= p1y_r;
    p2x <= p2x_r;  p2y <= p2y_r;
    p2dir     <= p2d;
    score1    <= s1;
    score2    <= s2;
    result    <= res;
    speed_lvl <= spd;
    move_cnt  <= mcnt;

    -- ======== transisi state ========
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state   <= S_TITLE;
                s1      <= (others => '0');
                s2      <= (others => '0');
                res     <= "00";
                spd     <= (others => '0');
                mcnt    <= (others => '0');
                clr     <= (others => '0');
                p1_pend <= TURN_NONE;
                p2_pend <= TURN_NONE;
                crash1  <= '0';
                crash2  <= '0';
                wait_cnt <= 0;
            else
                -- simpan perintah belok kapan saja (dipakai saat tick berikutnya)
                if p1_left_p = '1' then
                    p1_pend <= TURN_LEFT;
                elsif p1_right_p = '1' then
                    p1_pend <= TURN_RIGHT;
                end if;
                if bot_en = '0' then
                    if p2_left_p = '1' then
                        p2_pend <= TURN_LEFT;
                    elsif p2_right_p = '1' then
                        p2_pend <= TURN_RIGHT;
                    end if;
                end if;

                case state is
                    when S_TITLE =>
                        if start_p = '1' then
                            s1    <= (others => '0');
                            s2    <= (others => '0');
                            clr   <= (others => '0');
                            state <= S_CLEAR;
                        end if;

                    when S_CLEAR =>                       -- kosongkan 1024 sel
                        if clr = 1023 then
                            p1x_r  <= to_unsigned(P1_X0, 5);
                            p1y_r  <= to_unsigned(P1_Y0, 5);
                            p1d    <= DIR_RIGHT;
                            p2x_r  <= to_unsigned(P2_X0, 5);
                            p2y_r  <= to_unsigned(P2_Y0, 5);
                            p2d    <= DIR_LEFT;
                            res    <= "00";
                            spd    <= (others => '0');
                            mcnt   <= (others => '0');
                            crash1 <= '0';
                            crash2 <= '0';
                            state  <= S_SPAWN1;
                        else
                            clr <= clr + 1;
                        end if;

                    when S_SPAWN1 =>
                        state <= S_SPAWN2;

                    when S_SPAWN2 =>
                        p1_pend <= TURN_NONE;
                        p2_pend <= TURN_NONE;
                        state   <= S_PLAY;

                    when S_PLAY =>
                        if tick = '1' and pause = '0' then
                            if bot_en = '1' then
                                state <= S_AI_START;
                            else
                                state <= S_MOVE;
                            end if;
                        end if;

                    when S_AI_START =>
                        state <= S_AI_WAIT;

                    when S_AI_WAIT =>
                        if ai_done = '1' then
                            p2_pend <= ai_turn;
                            state   <= S_MOVE;
                        end if;

                    when S_MOVE =>                        -- terapkan belokan, hitung tujuan
                        p1d <= m1d;  n1x <= m1x;  n1y <= m1y;  w1 <= m1w;
                        p2d <= m2d;  n2x <= m2x;  n2y <= m2y;  w2 <= m2w;
                        p1_pend <= TURN_NONE;
                        p2_pend <= TURN_NONE;
                        state   <= S_RD1;

                    when S_RD1 =>                         -- alamat tujuan P1 ke BRAM
                        state <= S_RD2;

                    when S_RD2 =>                         -- data P1 siap, alamat P2 ke BRAM
                        if w1 = '1' or mem_rdata /= CELL_EMPTY then
                            crash1 <= '1';
                        else
                            crash1 <= '0';
                        end if;
                        state <= S_CHK2;

                    when S_CHK2 =>                        -- data P2 siap
                        if w2 = '1' or mem_rdata /= CELL_EMPTY then
                            crash2 <= '1';
                        else
                            crash2 <= '0';
                        end if;
                        if n1x = n2x and n1y = n2y then   -- tabrakan kepala-ke-kepala
                            crash1 <= '1';
                            crash2 <= '1';
                        end if;
                        state <= S_WR1;

                    when S_WR1 =>                         -- jejak P1 ditulis (lihat mem_we)
                        if crash1 = '0' then
                            p1x_r <= n1x;
                            p1y_r <= n1y;
                        end if;
                        state <= S_WR2;

                    when S_WR2 =>
                        if crash2 = '0' then
                            p2x_r <= n2x;
                            p2y_r <= n2y;
                        end if;
                        state <= S_RESOLVE;

                    when S_RESOLVE =>
                        mcnt <= mcnt + 1;
                        if crash1 = '1' or crash2 = '1' then
                            if crash1 = '0' then
                                res <= "01";               -- P1 menang ronde
                                s1  <= s1 + 1;
                            elsif crash2 = '0' then
                                res <= "10";               -- P2 menang ronde
                                s2  <= s2 + 1;
                            else
                                res <= "11";               -- seri
                            end if;
                            wait_cnt <= 0;
                            state    <= S_ROUND_OVER;
                        else
                            if mcnt(3 downto 0) = "1111" and spd /= 7 then
                                spd <= spd + 1;           -- makin cepat tiap 16 langkah
                            end if;
                            state <= S_PLAY;
                        end if;

                    when S_ROUND_OVER =>
                        if wait_cnt = ROUND_DELAY then
                            if s1 = WIN_SCORE or s2 = WIN_SCORE then
                                state <= S_MATCH_OVER;
                            else
                                clr   <= (others => '0');
                                state <= S_CLEAR;
                            end if;
                        else
                            wait_cnt <= wait_cnt + 1;
                        end if;

                    when S_MATCH_OVER =>
                        if start_p = '1' then
                            s1    <= (others => '0');
                            s2    <= (others => '0');
                            clr   <= (others => '0');
                            state <= S_CLEAR;
                        end if;
                end case;
            end if;
        end if;
    end process;

end architecture behavioral;
