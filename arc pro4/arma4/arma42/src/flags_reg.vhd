library ieee;
use ieee.std_logic_1164.all;
use work.arma_pkg.all;

entity flags_reg is
    port(
        clk   : in  std_logic;
        rst   : in  std_logic;
        we    : in  std_logic;
        din   : in  flags_t;
        dout  : out flags_t
    );
end entity;

architecture rtl of flags_reg is
    signal flags_q : flags_t := (z => '0', s => '0', c => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                flags_q <= (z => '0', s => '0', c => '0');
            else
                if we = '1' then
                    flags_q <= din;
                end if;
            end if;
        end if;
    end process;

    dout <= flags_q;
end architecture;