-- tb_cpu.vhd : complete CPU testbench with probes and small program
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity tb_cpu is
end entity;

architecture sim of tb_cpu is
  signal clk       : std_logic := '0';
  signal rst       : std_logic := '1';

  -- Probe signals
  signal PC_s        : unsigned(8 downto 0);
  signal R_out_s     : reg_array_t;
  signal ALU_res_s   : reg_t;
  signal ALU_flags_s : flags_t;
  signal Mem_addr_s  : unsigned(8 downto 0);
  signal Mem_dout_s  : std_logic_vector(7 downto 0);

  -- Clock period
  constant clk_period : time := 20 ns;

begin

  ------------------------------------------------------------------
  -- Clock generation
  clk_process : process
  begin
    while true loop
      clk <= '0';
      wait for clk_period/2;
      clk <= '1';
      wait for clk_period/2;
    end loop;
  end process;

  ------------------------------------------------------------------
  -- Reset pulse
  rst_process : process
  begin
    rst <= '1';
    wait for 40 ns;  -- hold reset for 2 clock cycles
    rst <= '0';
    wait;
  end process;

  ------------------------------------------------------------------
  -- Instantiate CPU top
  UUT: entity work.cpu_top
    port map(
      clk        => clk,
      rst        => rst,
      PC_s       => PC_s,
      R_out_s    => R_out_s,
      ALU_res_s  => ALU_res_s,
      ALU_flags_s=> ALU_flags_s,
      Mem_addr_s => Mem_addr_s,
      Mem_dout_s => Mem_dout_s
    );

  ------------------------------------------------------------------
  -- Memory initialization (placeholder)
  -- Note: if your memory entity provides a way to preload content (file or port),
  -- use that. Otherwise edit memory.vhd to initialize its internal array.
  mem_init_process : process
  begin
    wait until rst = '0';
    -- Example: place program bytes into memory inside memory.vhd or via file
    -- e.g. memory(0) <= x"12"; memory(1) <= x"34"; ...
    wait;
  end process;

  ------------------------------------------------------------------
  -- Probe / monitor process
  monitor_proc: process(clk)
  begin
    if rising_edge(clk) then
      report "Time=" & time'image(now) &
             " PC=" & integer'image(to_integer(PC_s)) &
             " R0=" & integer'image(to_integer(unsigned(R_out_s(0)))) &
             " R1=" & integer'image(to_integer(unsigned(R_out_s(1)))) &
             " R2=" & integer'image(to_integer(unsigned(R_out_s(2)))) &
             " ALU_res=" & integer'image(to_integer(unsigned(ALU_res_s))) &
             " Flags(Z,S,C)=" &
               std_logic'image(ALU_flags_s.z) & "," &
               std_logic'image(ALU_flags_s.s) & "," &
               std_logic'image(ALU_flags_s.c);
    end if;
  end process;

  ------------------------------------------------------------------
  -- End simulation after a timeout to avoid infinite runs
  stop_proc : process
  begin
    wait for 5000 ns;   -- <-- adjust duration as needed
    report "Simulation timeout reached. Stopping." severity failure;
  end process;

end architecture;
