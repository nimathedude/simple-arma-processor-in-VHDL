-- tb_regfile.vhd : quick sanity test for regfile8x8
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity tb_regfile is
end entity;

architecture sim of tb_regfile is
  signal clk     : std_logic := '0';
  signal rst     : std_logic := '0';
  signal we      : std_logic := '0';
  signal waddr   : rindex_t  := (others => '0');
  signal wdata   : reg_t     := (others => '0');
  signal raddr_a : rindex_t  := (others => '0');
  signal rdata_a : reg_t;
  signal raddr_b : rindex_t  := (others => '0');
  signal rdata_b : reg_t;

begin
  -- DUT
  UUT: entity work.regfile8x8
    port map(
      clk => clk, rst => rst, we => we,
      waddr => waddr, wdata => wdata,
      raddr_a => raddr_a, rdata_a => rdata_a,
      raddr_b => raddr_b, rdata_b => rdata_b
    );

  -- clock
  clk <= not clk after 5 ns;

  -- stimulus
  process
  begin
    -- reset
    rst <= '1';
    wait for 12 ns;
    rst <= '0';
    wait for 10 ns;

    -- write 0xAA to R3
    we    <= '1';
    waddr <= to_unsigned(3,3);
    wdata <= x"AA";
    wait for 10 ns;

    -- write 0x55 to R5
    waddr <= to_unsigned(5,3);
    wdata <= x"55";
    wait for 10 ns;
    we <= '0';

    -- read back on both ports
    raddr_a <= to_unsigned(3,3);
    raddr_b <= to_unsigned(5,3);
    wait for 10 ns;

    -- overwrite R1 (accumulator) with 0x1F
    we    <= '1';
    waddr <= R1_IDX;
    wdata <= x"1F";
    wait for 10 ns;
    we    <= '0';

    -- check reads
    raddr_a <= R1_IDX;
    raddr_b <= to_unsigned(3,3);
    wait for 20 ns;

    -- finish
    wait;
  end process;
end architecture;
