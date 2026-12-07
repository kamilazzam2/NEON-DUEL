-- =============================================================================
-- move_logic.vhd
-- Menghitung arah baru, posisi berikutnya, dan apakah posisi itu dinding.
-- Gaya: DATAFLOW murni (selected & conditional signal assignment)
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity move_logic is
    port (
        x_i    : in  unsigned(4 downto 0);
        y_i    : in  unsigned(4 downto 0);
        dir_i  : in  unsigned(1 downto 0);
        turn_i : in  std_logic_vector(1 downto 0);   -- 00 lurus, 01 kanan, 10 kiri
        dir_o  : out unsigned(1 downto 0);
        x_o    : out unsigned(4 downto 0);
        y_o    : out unsigned(4 downto 0);
        wall_o : out std_logic                       -- '1' jika posisi berikutnya dinding
    );
end entity move_logic;

architecture dataflow of move_logic is
    signal d      : unsigned(1 downto 0);
    signal nx, ny : unsigned(4 downto 0);
begin
    -- 1) arah setelah belok
    with turn_i select
        d <= dir_i + 1 when "01",       -- kanan
             dir_i - 1 when "10",       -- kiri
             dir_i     when others;     -- lurus

    -- 2) posisi berikutnya sesuai arah
    with d select
        nx <= x_i + 1 when "01",        -- kanan
              x_i - 1 when "11",        -- kiri
              x_i     when others;

    with d select
        ny <= y_i - 1 when "00",        -- atas
              y_i + 1 when "10",        -- bawah
              y_i     when others;

    -- 3) dinding = tepi arena
    wall_o <= '1' when (nx = 0) or (nx = 31) or (ny = 0) or (ny = 31) else '0';

    dir_o <= d;
    x_o   <= nx;
    y_o   <= ny;
end architecture dataflow;
