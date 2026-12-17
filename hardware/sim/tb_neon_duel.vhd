library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_neon_duel is
end entity;

architecture sim of tb_neon_duel is
    signal clk       : std_logic := '0';
    signal fin       : std_logic := '0';
    signal rstn      : std_logic := '0';
    signal btn, sw   : std_logic_vector(3 downto 0) := (others => '0');
    signal led       : std_logic_vector(3 downto 0);
    signal r6, g6, b6 : std_logic;
    signal ps_cmd    : std_logic_vector(31 downto 0) := (others => '0');
    signal ps_ram, ps_status, ps_info : std_logic_vector(31 downto 0);
begin
    clk <= not clk after 5 ns when fin = '0' else '0';

    -- CLK_HZ kecil: 1 ms = 1 clock, 1 langkah = 160 clock, jeda ronde = 2000 clock
    uut : entity work.neon_duel
        generic map (CLK_HZ => 1000)
        port map (clk => clk, rstn => rstn, btn => btn, sw => sw, led => led,
                  led6_r => r6, led6_g => g6, led6_b => b6,
                  ps_cmd => ps_cmd, ps_ram => ps_ram,
                  ps_status => ps_status, ps_info => ps_info);

    stim : process
        variable errors : natural := 0;

        procedure tick(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
        end procedure;

        procedure pulse(b : natural) is
        begin
            ps_cmd(b) <= '1'; tick(2);
            ps_cmd(b) <= '0'; tick(2);
        end procedure;

        function phase_of(s : std_logic_vector(31 downto 0)) return natural is
        begin
            return to_integer(unsigned(s(26 downto 24)));
        end function;

        procedure wait_phase(p : natural) is
        begin
            for i in 1 to 20000 loop
                exit when phase_of(ps_status) = p;
                tick(1);
            end loop;
            if phase_of(ps_status) /= p then
                errors := errors + 1;
                report "Timeout menunggu fase " & integer'image(p) severity error;
            end if;
        end procedure;

        procedure expect(val, exp : natural; name : string) is
        begin
            if val /= exp then
                errors := errors + 1;
                report name & " salah: dapat " & integer'image(val) &
                       ", harusnya " & integer'image(exp) severity error;
            end if;
        end procedure;

        procedure expect_cell(x, y, exp : natural) is
        begin
            ps_cmd(9 downto 0) <= std_logic_vector(to_unsigned(y*32 + x, 10));
            tick(3);
            expect(to_integer(unsigned(ps_ram(1 downto 0))), exp, "Sel arena");
        end procedure;
    begin
        rstn <= '0'; tick(5);
        rstn <= '1'; tick(5);

        -- 1) layar judul
        expect(phase_of(ps_status), 0, "Fase awal");

        -- 2) start -> clear -> main
        pulse(10);
        wait_phase(2);
        expect_cell(5, 16, 1);                         -- posisi awal P1
        expect_cell(26, 15, 2);                        -- posisi awal P2
        expect_cell(10, 10, 0);                        -- sel kosong

        -- 3) setelah langkah ke-1, P2 belok kiri (dari "kiri" jadi "bawah")
        for i in 1 to 2000 loop
            exit when to_integer(unsigned(ps_info(15 downto 0))) = 1;
            tick(1);
        end loop;
        pulse(14);

        -- 4) P2 turun dan menabrak dinding bawah di langkah ke-17 -> P1 menang
        wait_phase(3);
        expect(to_integer(unsigned(ps_info(15 downto 0))), 17, "Jumlah langkah");
        expect(to_integer(unsigned(ps_status(28 downto 27))), 1, "Hasil ronde (P1 menang)");
        expect(to_integer(unsigned(ps_status(21 downto 20))), 1, "Skor P1");
        expect(to_integer(unsigned(ps_status(23 downto 22))), 0, "Skor P2");
        expect(to_integer(unsigned(ps_status(4 downto 0))),   22, "P1 x");
        expect(to_integer(unsigned(ps_status(9 downto 5))),   16, "P1 y");
        expect(to_integer(unsigned(ps_status(14 downto 10))), 25, "P2 x");
        expect(to_integer(unsigned(ps_status(19 downto 15))), 30, "P2 y");
        expect_cell(25, 20, 2);                        -- jejak P2 tercatat di BRAM
        if led /= "0001" then
            errors := errors + 1;
            report "LED skor salah" severity error;
        end if;

        -- 5) pause dinyalakan sebelum ronde berikutnya mulai
        ps_cmd(11) <= '1';
        tick(2);
        expect(to_integer(unsigned(ps_info(19 downto 19))), 1, "Flag pause");

        -- 6) ronde baru otomatis setelah jeda, tapi tidak bergerak karena pause
        wait_phase(2);
        expect(to_integer(unsigned(ps_info(15 downto 0))), 0, "Langkah ronde baru");
        tick(1000);
        expect(to_integer(unsigned(ps_info(15 downto 0))), 0, "Langkah saat pause");
        ps_cmd(11) <= '0';

        report "tb_neon_duel selesai. Total error = " & integer'image(errors) severity note;
        fin <= '1';
        wait;
    end process;
end architecture sim;
