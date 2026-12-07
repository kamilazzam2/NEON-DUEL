-- =============================================================================
-- arena_ram.vhd
-- Simple Dual-Port RAM 1024 x 2 bit = arena 32x32
-- Port tulis: jejak motor / clear. Port baca: cek tabrakan, bot AI, PS.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity arena_ram is
    generic (
        ADDR_W : positive := 10;
        DATA_W : positive := 2
    );
    port (
        clk   : in  std_logic;
        we    : in  std_logic;
        waddr : in  std_logic_vector(ADDR_W-1 downto 0);
        din   : in  std_logic_vector(DATA_W-1 downto 0);
        raddr : in  std_logic_vector(ADDR_W-1 downto 0);
        dout  : out std_logic_vector(DATA_W-1 downto 0)
    );
end entity arena_ram;

architecture rtl of arena_ram is
    type ram_t is array (0 to 2**ADDR_W - 1) of std_logic_vector(DATA_W-1 downto 0);
    signal ram : ram_t := (others => (others => '0'));
    attribute ram_style : string;
    attribute ram_style of ram : signal is "block";
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                ram(to_integer(unsigned(waddr))) <= din;
            end if;
            dout <= ram(to_integer(unsigned(raddr)));   -- baca sinkron (latency 1)
        end if;
    end process;
end architecture rtl;
