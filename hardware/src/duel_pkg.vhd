-- =============================================================================
-- duel_pkg.vhd
-- Package bersama NEON DUEL: tipe data, konstanta, dan function bantu
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package duel_pkg is
    subtype coord_t is unsigned(4 downto 0);              -- koordinat 0..31
    subtype dir_t   is unsigned(1 downto 0);              -- arah gerak
    subtype cell_t  is std_logic_vector(1 downto 0);      -- isi sel arena
    subtype turn_t  is std_logic_vector(1 downto 0);      -- perintah belok

    constant DIR_UP    : dir_t := "00";
    constant DIR_RIGHT : dir_t := "01";
    constant DIR_DOWN  : dir_t := "10";
    constant DIR_LEFT  : dir_t := "11";

    constant CELL_EMPTY : cell_t := "00";
    constant CELL_P1    : cell_t := "01";
    constant CELL_P2    : cell_t := "10";

    constant TURN_NONE  : turn_t := "00";
    constant TURN_RIGHT : turn_t := "01";                 -- searah jarum jam
    constant TURN_LEFT  : turn_t := "10";                 -- berlawanan jarum jam

    constant P1_X0 : natural := 5;                        -- posisi awal P1 (menghadap kanan)
    constant P1_Y0 : natural := 16;
    constant P2_X0 : natural := 26;                       -- posisi awal P2 (menghadap kiri)
    constant P2_Y0 : natural := 15;
    constant WIN_SCORE : natural := 3;                    -- best of 5

    function cell_addr(x, y : coord_t) return std_logic_vector;
    function turn_dir(d : dir_t; t : turn_t) return dir_t;
end package duel_pkg;

package body duel_pkg is

    -- alamat BRAM = y*32 + x  (y di 5 bit atas, x di 5 bit bawah)
    function cell_addr(x, y : coord_t) return std_logic_vector is
        variable a : std_logic_vector(9 downto 0);
    begin
        a(9 downto 5) := std_logic_vector(y);
        a(4 downto 0) := std_logic_vector(x);
        return a;
    end function;

    -- arah setelah belok
    function turn_dir(d : dir_t; t : turn_t) return dir_t is
    begin
        if t = TURN_RIGHT then
            return d + 1;
        elsif t = TURN_LEFT then
            return d - 1;
        else
            return d;
        end if;
    end function;

end package body duel_pkg;
