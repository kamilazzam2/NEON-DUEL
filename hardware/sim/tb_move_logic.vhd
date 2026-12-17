library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_move_logic is
end entity;

architecture sim of tb_move_logic is
    signal x_i, y_i : unsigned(4 downto 0) := (others => '0');
    signal dir_i    : unsigned(1 downto 0) := (others => '0');
    signal turn_i   : std_logic_vector(1 downto 0) := "00";
    signal dir_o    : unsigned(1 downto 0);
    signal x_o, y_o : unsigned(4 downto 0);
    signal wall_o   : std_logic;

    type int_arr is array (natural range <>) of integer;
    constant DX : int_arr(0 to 3) := (0, 1, 0, -1);    -- atas, kanan, bawah, kiri
    constant DY : int_arr(0 to 3) := (-1, 0, 1, 0);
    constant PX : int_arr(0 to 2) := (1, 10, 30);      -- posisi uji (tepi & tengah)
    constant PY : int_arr(0 to 2) := (1, 10, 30);
begin
    uut : entity work.move_logic
        port map (x_i => x_i, y_i => y_i, dir_i => dir_i, turn_i => turn_i,
                  dir_o => dir_o, x_o => x_o, y_o => y_o, wall_o => wall_o);

    stim : process
        variable errors : natural := 0;
        variable ed, ex, ey : integer;
        variable ew : std_logic;
    begin
        for p in 0 to 2 loop
            for d in 0 to 3 loop
                for t in 0 to 2 loop                    -- 0 lurus, 1 kanan, 2 kiri
                    x_i    <= to_unsigned(PX(p), 5);
                    y_i    <= to_unsigned(PY(p), 5);
                    dir_i  <= to_unsigned(d, 2);
                    turn_i <= std_logic_vector(to_unsigned(t, 2));
                    wait for 10 ns;

                    -- model referensi
                    if t = 1 then
                        ed := (d + 1) mod 4;
                    elsif t = 2 then
                        ed := (d + 3) mod 4;
                    else
                        ed := d;
                    end if;
                    ex := PX(p) + DX(ed);
                    ey := PY(p) + DY(ed);
                    if ex = 0 or ex = 31 or ey = 0 or ey = 31 then
                        ew := '1';
                    else
                        ew := '0';
                    end if;

                    if to_integer(dir_o) /= ed or to_integer(x_o) /= ex or
                       to_integer(y_o) /= ey or wall_o /= ew then
                        errors := errors + 1;
                        report "SALAH: pos=" & integer'image(p) & " dir=" & integer'image(d) &
                               " turn=" & integer'image(t) severity error;
                    end if;
                end loop;
            end loop;
        end loop;
        report "tb_move_logic selesai. Total error = " & integer'image(errors) severity note;
        wait;
    end process;
end architecture sim;
