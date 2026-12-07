-- =============================================================================
-- ai_bot.vhd
-- Bot AI untuk P2. Menelusuri 3 kandidat arah (lurus, kiri, kanan) sejauh
-- "depth" kotak di BRAM, lalu memilih arah dengan ruang kosong terbanyak.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.duel_pkg.all;

entity ai_bot is
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        start    : in  std_logic;                       -- pulsa: mulai berpikir
        depth    : in  unsigned(2 downto 0);            -- jarak pandang 1..7
        x_i      : in  unsigned(4 downto 0);            -- posisi & arah P2
        y_i      : in  unsigned(4 downto 0);
        dir_i    : in  unsigned(1 downto 0);
        mem_addr : out std_logic_vector(9 downto 0);    -- ke port baca BRAM
        mem_data : in  std_logic_vector(1 downto 0);
        done     : out std_logic;                       -- pulsa: keputusan siap
        turn_o   : out std_logic_vector(1 downto 0)     -- keputusan belok
    );
end entity ai_bot;

architecture behavioral of ai_bot is
    type state_t is (S_IDLE, S_SETUP, S_PROBE, S_WAIT, S_CHECK, S_NEXT, S_DECIDE);
    signal state  : state_t := S_IDLE;

    signal hx, hy : unsigned(4 downto 0) := (others => '0');   -- kepala (disalin saat start)
    signal hdir   : unsigned(1 downto 0) := (others => '0');
    signal px, py : unsigned(4 downto 0) := (others => '0');   -- titik penelusuran
    signal pdir   : unsigned(1 downto 0) := (others => '0');
    signal qx, qy : unsigned(4 downto 0) := (others => '0');   -- kotak yang sedang dicek
    signal cand   : unsigned(1 downto 0) := (others => '0');   -- 0 lurus, 1 kiri, 2 kanan
    signal cnt    : unsigned(2 downto 0) := (others => '0');
    signal sc0, sc1, sc2 : unsigned(2 downto 0) := (others => '0');

    signal nx, ny : unsigned(4 downto 0);
    signal nwall  : std_logic;
    signal addr_r : std_logic_vector(9 downto 0) := (others => '0');
    signal done_r : std_logic := '0';
    signal turn_r : std_logic_vector(1 downto 0) := TURN_NONE;
begin
    -- "kaki" penelusur: move_logic yang sama dengan pemain (reuse)
    u_probe : entity work.move_logic
        port map (
            x_i    => px,
            y_i    => py,
            dir_i  => pdir,
            turn_i => TURN_NONE,
            dir_o  => open,
            x_o    => nx,
            y_o    => ny,
            wall_o => nwall
        );

    mem_addr <= addr_r;
    done     <= done_r;
    turn_o   <= turn_r;

    process(clk)
    begin
        if rising_edge(clk) then
            done_r <= '0';
            if rst = '1' then
                state  <= S_IDLE;
                turn_r <= TURN_NONE;
            else
                case state is
                    when S_IDLE =>
                        if start = '1' then
                            hx    <= x_i;
                            hy    <= y_i;
                            hdir  <= dir_i;
                            cand  <= "00";
                            state <= S_SETUP;
                        end if;

                    when S_SETUP =>                      -- siapkan penelusuran kandidat
                        px  <= hx;
                        py  <= hy;
                        cnt <= (others => '0');
                        if cand = 0 then
                            pdir <= hdir;
                        elsif cand = 1 then
                            pdir <= turn_dir(hdir, TURN_LEFT);
                        else
                            pdir <= turn_dir(hdir, TURN_RIGHT);
                        end if;
                        state <= S_PROBE;

                    when S_PROBE =>                      -- kotak berikutnya dinding?
                        if nwall = '1' then
                            state <= S_NEXT;
                        else
                            addr_r <= cell_addr(nx, ny);
                            qx     <= nx;
                            qy     <= ny;
                            state  <= S_WAIT;
                        end if;

                    when S_WAIT =>                       -- tunggu latency BRAM
                        state <= S_CHECK;

                    when S_CHECK =>                      -- kotak berisi jejak?
                        if mem_data /= CELL_EMPTY then
                            state <= S_NEXT;
                        else
                            cnt <= cnt + 1;
                            px  <= qx;
                            py  <= qy;
                            if cnt + 1 = depth then
                                state <= S_NEXT;
                            else
                                state <= S_PROBE;
                            end if;
                        end if;

                    when S_NEXT =>                       -- simpan skor kandidat
                        if cand = 0 then
                            sc0 <= cnt;
                        elsif cand = 1 then
                            sc1 <= cnt;
                        else
                            sc2 <= cnt;
                        end if;
                        if cand = 2 then
                            state <= S_DECIDE;
                        else
                            cand  <= cand + 1;
                            state <= S_SETUP;
                        end if;

                    when S_DECIDE =>                     -- pilih ruang paling lega
                        if sc0 >= sc1 and sc0 >= sc2 then
                            turn_r <= TURN_NONE;         -- utamakan lurus jika seri
                        elsif sc1 >= sc2 then
                            turn_r <= TURN_LEFT;
                        else
                            turn_r <= TURN_RIGHT;
                        end if;
                        done_r <= '1';
                        state  <= S_IDLE;
                end case;
            end if;
        end if;
    end process;
end architecture behavioral;
