-- tb_alu_all.vhd : Exhaustive ALU testbench (VHDL-93, Active-HDL friendly)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity tb_alu_all is
end entity;

architecture sim of tb_alu_all is
  signal op        : std_logic_vector(3 downto 0) := (others => '0');
  signal a, b      : reg_t := (others => '0');
  signal shamt     : reg_t := (others => '0');
  signal res       : reg_t;
  signal flags     : flags_t;
  signal carry_out : std_logic;

  constant T : time := 10 ns;

  -- ??????? ???? ???????? ?????? ?? ???/?????
  function add9(x, y : std_logic_vector(7 downto 0)) return unsigned is
    variable t : unsigned(8 downto 0);
  begin
    t := ('0' & unsigned(x)) + ('0' & unsigned(y));
    return t;
  end;

  function sub9(x, y : std_logic_vector(7 downto 0)) return unsigned is
    variable t : unsigned(8 downto 0);
  begin
    t := ('0' & unsigned(x)) - ('0' & unsigned(y));
    return t;
  end;

begin
  -- DUT
  UUT: entity work.alu
    port map(
      op        => op,
      a         => a,
      b         => b,
      shamt     => shamt,
      carry_in  => '0',
      res       => res,
      carry_out => carry_out,
      flags     => flags
    );

  -- Stimuli + Checks (???? ???????? ?????? ?? VHDL-93)
  stim: process
    variable t9 : unsigned(8 downto 0);
  begin
    ----------------------------------------------------------------
    -- ADD
    op <= OP_ADD; a <= x"0F"; b <= x"01"; shamt <= (others=>'0');
    wait for T;
    t9 := add9(x"0F", x"01");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.z='0' and flags.s=t9(7) and flags.c=t9(8))
      report "FAIL ADD 0F+01" severity error;

    op <= OP_ADD; a <= x"FF"; b <= x"01"; shamt <= (others=>'0');
    wait for T;
    t9 := add9(x"FF", x"01");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.c=t9(8))
      report "FAIL ADD FF+01 carry" severity error;

    ----------------------------------------------------------------
    -- SUB
    op <= OP_SUB; a <= x"10"; b <= x"01"; shamt <= (others=>'0');
    wait for T;
    t9 := sub9(x"10", x"01");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.s=t9(7) and flags.c=t9(8))
      report "FAIL SUB 10-01" severity error;

    op <= OP_SUB; a <= x"00"; b <= x"01"; shamt <= (others=>'0');
    wait for T;
    t9 := sub9(x"00", x"01");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.c=t9(8))
      report "FAIL SUB 00-01 borrow" severity error;

    ----------------------------------------------------------------
    -- ADDI
    op <= OP_ADDI; a <= x"10"; b <= x"05"; shamt <= (others=>'0');  -- b ??? imm ?? ????
    wait for T;
    t9 := add9(x"10", x"05");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.c=t9(8))
      report "FAIL ADDI 10+05" severity error;

    ----------------------------------------------------------------
    -- MOV
    op <= OP_MOV; a <= x"77"; b <= (others=>'0'); shamt <= (others=>'0');
    wait for T;
    assert (res = x"77") report "FAIL MOV" severity error;

    ----------------------------------------------------------------
    -- CMP (??? ??????? ???????? res ??????? ?????? ????? ??????)
    op <= OP_CMP; a <= x"20"; b <= x"20"; shamt <= (others=>'0');
    wait for T;
    t9 := sub9(x"20", x"20");
    assert (flags.z='1' and flags.s=t9(7) and flags.c=t9(8))
      report "FAIL CMP 20 ? 20" severity error;

    ----------------------------------------------------------------
    -- XOR / AND
    op <= OP_XOR; a <= x"F0"; b <= x"0F"; shamt <= (others=>'0');
    wait for T;
    assert (res = x"FF") report "FAIL XOR F0^0F" severity error;

    op <= OP_AND; a <= x"F0"; b <= x"0F"; shamt <= (others=>'0');
    wait for T;
    assert (res = x"00" and flags.z='1')
      report "FAIL AND F0&0F" severity error;

    ----------------------------------------------------------------
    -- SHL / SHR (shamt = 1)
    op <= OP_SHL; a <= x"01"; b <= (others=>'0'); shamt <= x"01";
    wait for T;
    assert (res = x"02") report "FAIL SHL 01<<1" severity error;

    op <= OP_SHR; a <= x"80"; b <= (others=>'0'); shamt <= x"01";
    wait for T;
    assert (res = x"40") report "FAIL SHR 80>>1" severity error;

    ----------------------------------------------------------------
    -- COM / INC
    op <= OP_COM; a <= x"00"; b <= (others=>'0'); shamt <= (others=>'0');
    wait for T;
    assert (res = x"FF") report "FAIL COM ~00" severity error;

    op <= OP_INC; a <= x"FF"; b <= (others=>'0'); shamt <= (others=>'0');
    wait for T;
    t9 := add9(x"FF", x"01");
    assert (res = std_logic_vector(t9(7 downto 0)) and flags.z='1' and flags.c=t9(8))
      report "FAIL INC FF->00" severity error;

    ----------------------------------------------------------------
    report "ALU all tests DONE" severity failure;  -- stop sim gracefully
    wait;
  end process;
end architecture;
