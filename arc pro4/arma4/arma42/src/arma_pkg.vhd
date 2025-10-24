library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package arma_pkg is
    constant REG_WIDTH  : natural := 8;
    constant ADDR_WIDTH : natural := 9;
    constant WORD_WIDTH : natural := 16;

    subtype reg_t  is std_logic_vector(REG_WIDTH-1 downto 0);
    subtype word_t is std_logic_vector(WORD_WIDTH-1 downto 0);
    subtype addr_t is std_logic_vector(ADDR_WIDTH-1 downto 0);

    type reg_array_t is array(0 to 7) of reg_t;

    type flags_t is record
        z : std_logic;
        c : std_logic;
        s : std_logic;
    end record;

    subtype rindex_t is unsigned(2 downto 0);
    constant R0_IDX : rindex_t := to_unsigned(0, 3);
    constant R1_IDX : rindex_t := to_unsigned(1, 3);
    constant R2_IDX : rindex_t := to_unsigned(2, 3);
    constant R3_IDX : rindex_t := to_unsigned(3, 3);
    constant R4_IDX : rindex_t := to_unsigned(4, 3);
    constant R5_IDX : rindex_t := to_unsigned(5, 3);
    constant R6_IDX : rindex_t := to_unsigned(6, 3);
    constant R7_IDX : rindex_t := to_unsigned(7, 3);

    -- Opcodes
    constant OP_ADD  : std_logic_vector(3 downto 0) := "0000";
    constant OP_SUB  : std_logic_vector(3 downto 0) := "0001";
    constant OP_ADDI : std_logic_vector(3 downto 0) := "0010";
    constant OP_MOV  : std_logic_vector(3 downto 0) := "0011";
    constant OP_CMP  : std_logic_vector(3 downto 0) := "0100";
    constant OP_XOR  : std_logic_vector(3 downto 0) := "0101";
    constant OP_AND  : std_logic_vector(3 downto 0) := "0110";
    constant OP_SHL  : std_logic_vector(3 downto 0) := "0111";
    constant OP_SHR  : std_logic_vector(3 downto 0) := "1000";
    constant OP_COM  : std_logic_vector(3 downto 0) := "1001";
    constant OP_INC  : std_logic_vector(3 downto 0) := "1010";
    constant OP_LD   : std_logic_vector(3 downto 0) := "1011";
    constant OP_ST   : std_logic_vector(3 downto 0) := "1100";
    constant OP_BR   : std_logic_vector(3 downto 0) := "1101";
    constant OP_BZ   : std_logic_vector(3 downto 0) := "1110";
    constant OP_BNZ  : std_logic_vector(3 downto 0) := "1111";

    -- writeback sel
    constant WB_ALU : std_logic_vector(1 downto 0) := "00";
    constant WB_MEM : std_logic_vector(1 downto 0) := "01";

    -- Field extractors
    function get_opcode(i : word_t) return std_logic_vector;
    function get_rd(i : word_t) return rindex_t;
    function get_rs1(i : word_t) return rindex_t;
    function get_rs2(i : word_t) return rindex_t;
    function get_imm8(i : word_t) return std_logic_vector;
    function get_off8(i : word_t) return std_logic_vector;
end package;

package body arma_pkg is
    function get_opcode(i : word_t) return std_logic_vector is
    begin
        return i(15 downto 12);
    end;

    -- ?? «’·«Õ: ‘Ì›  Ìòù»Ì Ì  « ›Ì·œÂ«Ì —ÃÌ” — œ—”  œÌòıœ »‘‰
    function get_rd(i : word_t) return rindex_t is
    begin
        return unsigned(i(10 downto 8));
    end;

    function get_rs1(i : word_t) return rindex_t is
    begin
        return unsigned(i(7 downto 5));
    end;

    function get_rs2(i : word_t) return rindex_t is
    begin
        return unsigned(i(4 downto 2));
    end;

    function get_imm8(i : word_t) return std_logic_vector is
    begin
        return i(7 downto 0);
    end;

    function get_off8(i : word_t) return std_logic_vector is
    begin
        return i(7 downto 0);
    end;
end package body;
