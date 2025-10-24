library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity tb_alu is
end entity;

architecture sim of tb_alu is
    signal op    : std_logic_vector(3 downto 0);
    signal a, b  : reg_t := (others => '0');
    signal shamt : reg_t := (others => '0');
    signal res   : reg_t;
    signal flags : flags_t;
begin
    UUT: entity work.alu
        port map(
            op        => op,
            a         => a,
            b         => b,
            shamt     => shamt,
            res       => res,
            flags     => flags,
            carry_in  => '0'
        );

    process
    begin
        a <= x"12"; b <= x"34"; op <= OP_ADD; wait for 10 ns;
        a <= x"34"; b <= x"12"; op <= OP_SUB; wait for 10 ns;
        a <= x"10"; b <= x"05"; op <= OP_ADDI; wait for 10 ns;
        a <= x"77"; b <= x"00"; op <= OP_MOV; wait for 10 ns;
        a <= x"20"; b <= x"20"; op <= OP_CMP; wait for 10 ns;
        a <= x"F0"; b <= x"0F"; op <= OP_XOR; wait for 10 ns;
        a <= x"F0"; b <= x"0F"; op <= OP_AND; wait for 10 ns;
        a <= x"01"; shamt <= x"01"; op <= OP_SHL; wait for 10 ns;
        a <= x"80"; shamt <= x"01"; op <= OP_SHR; wait for 10 ns;
        a <= x"00"; op <= OP_COM; wait for 10 ns;
        a <= x"FF"; op <= OP_INC; wait for 10 ns;
        wait;
    end process;
end architecture;