library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity alu is
    port(
        op        : in  std_logic_vector(3 downto 0);
        a         : in  reg_t;
        b         : in  reg_t;
        shamt     : in  reg_t;
        carry_in  : in  std_logic := '0';
        res       : out reg_t;
        carry_out : out std_logic;
        flags     : out flags_t
    );
end entity;

architecture rtl of alu is
begin
    process(op, a, b, shamt, carry_in)
        variable av     : unsigned(7 downto 0);
        variable bv     : unsigned(7 downto 0);
        variable tmp9   : unsigned(8 downto 0);
        variable rv     : unsigned(7 downto 0);
        variable c_v    : std_logic;
        variable f_v    : flags_t;
        variable sh_amt : integer;
    begin
        av := unsigned(a);
        bv := unsigned(b);
        sh_amt := to_integer(unsigned(shamt(2 downto 0)));

        rv := (others => '0');
        c_v := '0';
        f_v.z := '0';
        f_v.c := '0';
        f_v.s := '0';

        case op is
            when OP_ADD =>
                if carry_in = '1' then
                    tmp9 := ('0' & av) + ('0' & bv) + 1;
                else
                    tmp9 := ('0' & av) + ('0' & bv);
                end if;
                rv := tmp9(7 downto 0);
                c_v := tmp9(8);

            when OP_SUB =>
                if carry_in = '1' then
                    tmp9 := ('0' & av) - ('0' & bv) - 1;
                else
                    tmp9 := ('0' & av) - ('0' & bv);
                end if;
                rv := tmp9(7 downto 0);
                c_v := tmp9(8);

            when OP_ADDI =>
                tmp9 := ('0' & av) + ('0' & bv);
                rv := tmp9(7 downto 0);
                c_v := tmp9(8);

            when OP_MOV =>
                rv := av;

            when OP_CMP =>
                tmp9 := ('0' & av) - ('0' & bv);
                rv := (others => '0');
                c_v := tmp9(8);

            when OP_XOR =>
                rv := av xor bv;

            when OP_AND =>
                rv := av and bv;

            when OP_SHL =>
                if sh_amt >= 0 and sh_amt <= 8 then
                    rv := shift_left(av, sh_amt);
                    if sh_amt > 0 then
                        tmp9 := ('0' & av) sll sh_amt;
                        c_v := tmp9(8);
                    end if;
                end if;

            when OP_SHR =>
                if sh_amt >= 0 and sh_amt <= 8 then
                    rv := shift_right(av, sh_amt);
                end if;

            when OP_COM =>
                rv := not av;

            when OP_INC =>
                tmp9 := ("0" & av) + 1;
                rv := tmp9(7 downto 0);
                c_v := tmp9(8);

            when others =>
                rv := (others => '0');
        end case;

        -- Flags
        if op = OP_CMP then
            if tmp9(7 downto 0) = to_unsigned(0, 8) then
                f_v.z := '1';
            end if;
            f_v.s := tmp9(7);
            f_v.c := c_v;
        else
            if rv = to_unsigned(0, 8) then
                f_v.z := '1';
            end if;
            f_v.s := rv(7);
            f_v.c := c_v;
        end if;

        res <= std_logic_vector(rv);
        flags <= f_v;
        carry_out <= c_v;
    end process;
end architecture;