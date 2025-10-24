-- tb_mem_pc.vhd : Testbench for memory and pc
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mem_pc is
end entity;

architecture sim of tb_mem_pc is
  signal clk    : std_logic := '0';
  signal rst    : std_logic := '0';
  signal load   : std_logic := '0';
  signal pc_nxt : unsigned(8 downto 0) := (others => '0');
  signal pc_out : unsigned(8 downto 0);

  signal addr   : unsigned(8 downto 0);
  signal din    : std_logic_vector(7 downto 0);
  signal dout   : std_logic_vector(7 downto 0);
  signal we     : std_logic := '0';

begin
  -- clock gen
  clk <= not clk after 5 ns;

  -- DUTs
  uut_pc : entity work.pc
    port map(clk => clk, rst => rst, load => load, pc_next => pc_nxt, pc_out => pc_out);

  uut_mem : entity work.memory
    port map(clk => clk, addr => addr, din => din, dout => dout, we => we);

  -- test process
  process
  begin
    -- Reset
    rst <= '1';
    wait for 12 ns;
    rst <= '0';

    -- Write some bytes into memory
    addr <= "000000001"; din <= x"AA"; we <= '1'; wait for 10 ns;
    addr <= "000000010"; din <= x"BB"; we <= '1'; wait for 10 ns;
    we <= '0';

    -- Let PC run a few cycles
    wait for 30 ns;

    -- Branch to address 0x010
    load <= '1'; pc_nxt <= to_unsigned(16, 9);
    wait for 10 ns;
    load <= '0';

    -- Read memory location 1 and 2
    addr <= "000000001"; wait for 10 ns;
    addr <= "000000010"; wait for 10 ns;

    wait for 50 ns;
    assert false report "Simulation finished" severity failure;
  end process;
end architecture;
