library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ai_bot is
end entity;

architecture sim of tb_ai_bot is
    type mem_t is array (0 to 1023) of std_logic_vector(1 downto 0);
    signal mem      : mem_t := (others => "00");
    signal clk      : std_logic := '0';
    signal fin      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal start    : std_logic := '0';
    signal depth    : unsigned(2 downto 0) := "111";
    signal x_i, y_i : unsigned(4 downto 0) := (others => '0');
    signal dir_i    : unsigned(1 downto 0) := (others => '0');
    signal mem_addr : std_logic_vector(9 downto 0);
    signal mem_data : std_logic_vector(1 downto 0) := "00";
    signal done     : std_logic;
    signal turn_o   : std_logic_vector(1 downto 0);
begin
    clk <= not clk after 5 ns when fin = '0' else '0';

    uut : entity work.ai_bot
        port map (clk => clk, rst => rst, start => start, depth => depth,
                  x_i => x_i, y_i => y_i, dir_i => dir_i,
                  mem_addr => mem_addr, mem_data => mem_data,
                  done => done, turn_o => turn_o);

    -- model BRAM: baca sinkron
    process(clk)
    begin
        if rising_edge(clk) then
            mem_data <= mem(to_integer(unsigned(mem_addr)));
        end if;
    end process;

    stim : process
        variable errors : natural := 0;

        procedure run_case(x, y, d, dp : natural; expect : std_logic_vector(1 downto 0);
                           name : string) is
        begin
            x_i   <= to_unsigned(x, 5);
            y_i   <= to_unsigned(y, 5);
            dir_i <= to_unsigned(d, 2);
            depth <= to_unsigned(dp, 3);
            wait until rising_edge(clk);
            start <= '1';
            wait until rising_edge(clk);
            start <= '0';
            wait until done = '1';
            wait for 1 ns;
            if turn_o /= expect then
                errors := errors + 1;
                report "Kasus " & name & " SALAH" severity error;
            end if;
        end procedure;
    begin
        wait until rising_edge(clk);
        rst <= '0';

        -- 1) di (29,10) menghadap kanan, dinding 2 kotak di depan, depth 7 -> belok KIRI
        run_case(29, 10, 1, 7, "10", "dinding_depan_sulit");

        -- 2) kondisi sama, depth 1 (semua arah skor 1) -> LURUS
        run_case(29, 10, 1, 1, "00", "dinding_depan_mudah");

        -- 3) di (10,10) menghadap atas, depan terhalang, kiri sempit -> belok KANAN
        mem(9*32 + 10)  <= "01";       -- (10,9) jejak tepat di depan
        mem(10*32 + 8)  <= "01";       -- (8,10) jejak 2 kotak di kiri
        run_case(10, 10, 0, 7, "01", "terjepit");

        report "tb_ai_bot selesai. Total error = " & integer'image(errors) severity note;
        fin <= '1';
        wait;
    end process;
end architecture sim;
