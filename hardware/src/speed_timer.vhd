-- =============================================================================
-- speed_timer.vhd
-- Pulsa 1 clock tiap "period" milidetik.
-- period = 160 - 8*level ms (normal) atau 120 - 8*level ms (turbo)
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity speed_timer is
    generic (
        CLK_HZ : positive := 100_000_000
    );
    port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        turbo : in  std_logic;
        level : in  unsigned(2 downto 0);     -- 0..7, naik selama ronde
        tick  : out std_logic
    );
end entity speed_timer;

architecture rtl of speed_timer is
    constant MS_MAX : natural := CLK_HZ / 1000 - 1;
    signal ms_cnt  : natural range 0 to MS_MAX := 0;
    signal ms_tick : std_logic := '0';
    signal per_cnt : natural range 0 to 255 := 0;
    signal period  : natural range 1 to 255;
begin
    period <= 120 - 8 * to_integer(level) when turbo = '1' else
              160 - 8 * to_integer(level);

    process(clk)
    begin
        if rising_edge(clk) then
            tick    <= '0';
            ms_tick <= '0';
            if rst = '1' then
                ms_cnt  <= 0;
                per_cnt <= 0;
            else
                -- prescaler 1 ms
                if ms_cnt = MS_MAX then
                    ms_cnt  <= 0;
                    ms_tick <= '1';
                else
                    ms_cnt <= ms_cnt + 1;
                end if;

                -- penghitung periode langkah
                if ms_tick = '1' then
                    if per_cnt >= period - 1 then
                        per_cnt <= 0;
                        tick    <= '1';
                    else
                        per_cnt <= per_cnt + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
end architecture rtl;
