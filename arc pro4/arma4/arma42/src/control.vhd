library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity control is
    port(
        instr    : in  word_t;
        flags    : in  flags_t;
        -- ALU / RF
        alu_op   : out std_logic_vector(3 downto 0);
        reg_we   : out std_logic;
        reg_dst  : out rindex_t;
        reg_src1 : out rindex_t;
        reg_src2 : out rindex_t;
        -- MEM / PC
        mem_we   : out std_logic;
        pc_we    : out std_logic;
        pc_src   : out std_logic_vector(1 downto 0); -- 00: seq, 01: branch
        -- Helpers
        use_imm  : out std_logic;     -- 1 ? ALU_B «“ imm8
        flags_we : out std_logic      -- 1 ? À»  Å—ç„ùÂ«
    );
end entity;

architecture rtl of control is
begin
    process(instr, flags)
        variable opcode : std_logic_vector(3 downto 0);
    begin
        -- ÅÌ‘ù›—÷ùÂ«
        alu_op   <= (others => '0');
        reg_we   <= '0';
        reg_dst  <= (others => '0');
        reg_src1 <= (others => '0');
        reg_src2 <= (others => '0');
        mem_we   <= '0';
        pc_we    <= '0';
        pc_src   <= "00";
        use_imm  <= '0';
        flags_we <= '0';

        opcode := get_opcode(instr);

        case opcode is
            -- ALU  òù”Ìò·
            when OP_ADD | OP_SUB | OP_XOR | OP_AND | OP_COM | OP_INC =>
                alu_op   <= opcode;
                reg_we   <= '1';
                reg_dst  <= get_rd(instr);
                reg_src1 <= get_rs1(instr);
                reg_src2 <= get_rs2(instr);
                flags_we <= '1';

            when OP_SHL | OP_SHR =>
                alu_op   <= opcode;
                reg_we   <= '1';
                reg_dst  <= get_rd(instr);
                reg_src1 <= get_rs1(instr);  -- œ«œÂ
                reg_src2 <= get_rs2(instr);  -- shamt «“ —ÃÌ” — œÊ„
                flags_we <= '1';

            when OP_ADDI =>
                alu_op   <= OP_ADDI;
                reg_we   <= '1';
                reg_dst  <= get_rd(instr);
                reg_src1 <= get_rs1(instr);
                use_imm  <= '1';             -- imm8 ? ALU_B
                flags_we <= '1';

            when OP_MOV =>
                alu_op   <= OP_MOV;
                reg_we   <= '1';
                reg_dst  <= get_rd(instr);
                reg_src1 <= get_rs1(instr);
                flags_we <= '0';             -- MOV Å—ç„ùÂ« —«  €ÌÌ— ‰œÂ

            when OP_CMP =>
                alu_op   <= OP_CMP;
                reg_we   <= '0';
                reg_src1 <= get_rs1(instr);
                reg_src2 <= get_rs2(instr);
                flags_we <= '1';

            -- Õ«›ŸÂ/Å—‘ („Ìù Ê‰‰ ç‰œ”Ìò· »«‘‰œ)
            when OP_LD =>
                -- ¬œ—” „ƒÀ— œ—  «Å ”«Œ Â „Ìù‘Êœ (rs1 + imm8)
                alu_op   <= OP_ADD;          -- ›ﬁÿ »—«Ì Ìòœ”  »Êœ‰
                reg_we   <= '1';             -- ‰Ê‘ ‰ ‰ ÌÃÂ? LD œ— „ﬁ’œ
                reg_dst  <= get_rd(instr);
                reg_src1 <= get_rs1(instr);
                use_imm  <= '1';
                flags_we <= '0';

            when OP_ST =>
                alu_op   <= OP_ADD;
                mem_we   <= '1';
                reg_we   <= '0';
                reg_src1 <= get_rs1(instr);  -- base
                reg_src2 <= get_rd(instr);   -- œ«œÂ? ‰Ê‘ ‰
                use_imm  <= '1';
                flags_we <= '0';

            when OP_BR =>
                pc_src <= "01";
                pc_we  <= '1';

            when OP_BZ =>
                if flags.z = '1' then
                    pc_src <= "01";
                    pc_we  <= '1';
                end if;

            when OP_BNZ =>
                if flags.z = '0' then
                    pc_src <= "01";
                    pc_we  <= '1';
                end if;

            when others =>
                null;
        end case;
    end process;
end architecture;
