-- =============================================================================
-- btn_conditioner.vhd
-- Sinkronisasi 2-FF + debounce + deteksi rising edge (pulsa 1 clock)
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity btn_conditioner is
    generic (
        CLK_HZ      : positive := 100_000_000;
        DEBOUNCE_MS : positive := 10
    );
    port (
        clk     : in  std_logic;
        btn_in  : in  std_logic;
        level_o : out std_logic;
        pulse_o : out std_logic
    );
end entity btn_conditioner;

architecture rtl of btn_conditioner is
    constant DB_MAX : natural := (CLK_HZ / 1000) * DEBOUNCE_MS;
    signal sync   : std_logic_vector(1 downto 0) := "00";
    signal stable : std_logic := '0';
    signal prev   : std_logic := '0';
    signal cnt    : natural range 0 to DB_MAX := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            sync <= sync(0) & btn_in;                 -- anti metastabil

            if sync(1) /= stable then
                if cnt = DB_MAX then                  -- stabil selama 10 ms
                    stable <= sync(1);
                    cnt    <= 0;
                else
                    cnt <= cnt + 1;
                end if;
            else
                cnt <= 0;
            end if;

            prev <= stable;
        end if;
    end process;

    level_o <= stable;
    pulse_o <= stable and not prev;                   -- 1 tekan = 1 pulsa
end architecture rtl;
