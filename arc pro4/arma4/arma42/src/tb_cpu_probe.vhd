library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity tb_cpu_probe is
end entity;

architecture sim of tb_cpu_probe is
  signal clk : std_logic := '0';
  signal rst : std_logic := '0';

  -- Probe signals
  signal PC_s       : unsigned(8 downto 0);
  signal R_out_s    : reg_array_t;
  signal ALU_res_s  : reg_t;
  signal ALU_flags_s: flags_t;
  signal Mem_addr_s : unsigned(8 downto 0);
  signal Mem_dout_s : std_logic_vector(7 downto 0);

begin
  ------------------------------------------------------------------
  -- Clock generation
  clk <= not clk after 5 ns;

  ------------------------------------------------------------------
  -- Instantiate CPU Top with probe ports
  UUT: entity work.cpu_top
    port map(
      clk         => clk,
      rst         => rst,
      PC_s        => PC_s,
      R_out_s     => R_out_s,
      ALU_res_s   => ALU_res_s,
      ALU_flags_s => ALU_flags_s,
      Mem_addr_s  => Mem_addr_s,
      Mem_dout_s  => Mem_dout_s
    );

  ------------------------------------------------------------------
  -- Stimulus process
  process
  begin
    -- Apply reset
    rst <= '1';
    wait for 20 ns;
    rst <= '0';

    -- Let CPU run some cycles
    wait for 300 ns;

    -- Finish simulation
    assert false report "CPU probe simulation finished" severity failure;
  end process;

end architecture;
