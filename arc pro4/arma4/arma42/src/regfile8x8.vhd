library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity regfile8x8 is
    port(
        clk      : in  std_logic;
        rst      : in  std_logic;
        we       : in  std_logic;
        waddr    : in  rindex_t;
        wdata    : in  reg_t;
        raddr_a  : in  rindex_t;
        rdata_a  : out reg_t;
        raddr_b  : in  rindex_t;
        rdata_b  : out reg_t
    );
end entity;

architecture rtl of regfile8x8 is
    signal regs : reg_array_t := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                regs <= (others => (others => '0'));
            else
                if we = '1' then
                    regs(to_integer(waddr)) <= wdata;
                end if;
            end if;
        end if;
    end process;

    rdata_a <= regs(to_integer(raddr_a));
    rdata_b <= regs(to_integer(raddr_b));
end architecture;