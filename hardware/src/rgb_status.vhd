-- =============================================================================
-- rgb_status.vhd
-- Judul: putih berkedip | Main: hijau | Ronde: warna pemenang | Juara: kedip
-- P1 = cyan, P2 = magenta, seri = kuning. Diredupkan PWM 1/16.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rgb_status is
    generic (
        CLK_HZ : positive := 100_000_000
    );
    port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        phase  : in  std_logic_vector(2 downto 0);
        result : in  std_logic_vector(1 downto 0);
        r      : out std_logic;
        g      : out std_logic;
        b      : out std_logic
    );
end entity rgb_status;

architecture rtl of rgb_status is
    constant BLINK_MAX : natural := CLK_HZ / 4 - 1;          -- kedip 2 Hz
    signal blink_cnt : natural range 0 to BLINK_MAX := 0;
    signal blink     : std_logic := '0';
    signal pwm       : unsigned(3 downto 0) := (others => '0');
    signal on_s      : std_logic;
    signal res_color : std_logic_vector(2 downto 0);         -- (R, G, B)
    signal color     : std_logic_vector(2 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                pwm       <= (others => '0');
                blink_cnt <= 0;
                blink     <= '0';
            else
                pwm <= pwm + 1;
                if blink_cnt = BLINK_MAX then
                    blink_cnt <= 0;
                    blink     <= not blink;
                else
                    blink_cnt <= blink_cnt + 1;
                end if;
            end if;
        end if;
    end process;

    on_s <= '1' when pwm = 0 else '0';

    with result select
        res_color <= "011" when "01",      -- cyan    : P1 menang
                     "101" when "10",      -- magenta : P2 menang
                     "110" when "11",      -- kuning  : seri
                     "000" when others;

    color <= "111"     when phase = "000" and blink = '1' else   -- judul
             "000"     when phase = "000" else
             "010"     when phase = "001" or phase = "010" else  -- main: hijau
             res_color when phase = "011" else                   -- ronde selesai
             res_color when blink = '1' else                     -- juara: berkedip
             "000";

    r <= color(2) and on_s;
    g <= color(1) and on_s;
    b <= color(0) and on_s;
end architecture rtl;
