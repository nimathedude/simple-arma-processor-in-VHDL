library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.arma_pkg.all;

entity cpu_top is
    port(
        clk : in std_logic;
        rst : in std_logic;

        -- Probes
        PC_s        : out unsigned(8 downto 0);
        R_out_s     : out reg_array_t;
        ALU_res_s   : out reg_t;
        ALU_flags_s : out flags_t;
        Mem_addr_s  : out unsigned(8 downto 0);
        Mem_dout_s  : out std_logic_vector(7 downto 0)
    );
end entity;

architecture structural of cpu_top is
    -- PC / Fetch
    signal pc_val    : unsigned(8 downto 0);
    signal pc_next   : unsigned(8 downto 0);
    signal pc_we     : std_logic;
    signal instr_reg : word_t := (others => '0');

    -- ?? ò‰ —· ›ç: SETUP/CAPTURE »—«Ì RAM ”‰ò—Ê‰
    signal pc_base : unsigned(8 downto 0) := (others => '0'); -- ¬œ—” Å«ÌÂ? Â„Ì‰ œ” Ê—
    signal byte_hi : std_logic := '1';                        -- »«Ì Ì òÂ „ÌùŒÊ«ÂÌ„ ´À» ª ò‰Ì„
    signal phase   : std_logic := '0';                        -- '0': SETUP addr,  '1': CAPTURE dout

    -- Memory (program)
    signal mem_addr : unsigned(8 downto 0);
    signal mem_dout : std_logic_vector(7 downto 0);
    signal mem_din  : std_logic_vector(7 downto 0) := (others => '0');
    signal mem_we   : std_logic := '0';

    -- Regfile / ALU
    signal reg_dout1  : reg_t;
    signal reg_dout2  : reg_t;
    signal reg_wdata  : reg_t;
    signal reg_waddr  : rindex_t;
    signal reg_raddr1 : rindex_t;
    signal reg_raddr2 : rindex_t;
    signal reg_we     : std_logic;
    signal regs_mirror: reg_array_t := (others => (others => '0'));

    signal alu_op     : std_logic_vector(3 downto 0);
    signal alu_res    : reg_t;
    signal alu_flags  : flags_t;

    -- Flags
    signal flags_q    : flags_t;
    signal flags_we   : std_logic;

    -- Control helpers
    signal use_imm    : std_logic;

    -- Immediates / ALU inputs
    signal imm8       : std_logic_vector(7 downto 0);
    signal off8       : std_logic_vector(7 downto 0);
    signal alu_a      : reg_t;
    signal alu_b      : reg_t;

    -- sign-extend 8?9
    function signext8_to9(x : std_logic_vector(7 downto 0)) return signed is
        variable r : signed(8 downto 0);
    begin
        r(7 downto 0) := signed(x);
        r(8) := x(7);
        return r;
    end function;

begin
    ----------------------------------------------------------------
    -- Probes
    PC_s        <= pc_val;
    Mem_addr_s  <= mem_addr;
    Mem_dout_s  <= mem_dout;
    ALU_res_s   <= alu_res;
    ALU_flags_s <= flags_q;
    R_out_s     <= regs_mirror;

    ----------------------------------------------------------------
    -- PC (byte-addressed)
    u_pc: entity work.pc
        port map(
            clk     => clk,
            rst     => rst,
            load    => pc_we,
            pc_next => pc_next,
            pc_out  => pc_val
        );

    -- pc_next = pc + 2 + signext(off8)
    proc_pc_next: process(pc_val, off8)
        variable off_s : signed(8 downto 0);
    begin
        off_s   := signext8_to9(off8);
        pc_next <= unsigned(signed(pc_val) + signext8_to9(x"02") + off_s);
    end process;

    ----------------------------------------------------------------
    -- ¬œ—” Õ«›ŸÂ »— „»‰«Ì pc_base Ê byte_hi (»—«Ì ´”Ìò· »⁄œª)
    mem_addr <= pc_base when byte_hi='1' else (pc_base + 1);

    u_mem: entity work.memory
        port map(
            clk  => clk,
            addr => mem_addr,
            din  => mem_din,
            dout => mem_dout,
            we   => mem_we
        );

    -- ?? œÊ-›«“: SETUP (¬œ—” œÂÌ) ? CAPTURE (ê—› ‰ mem_dout œ— ·»Â? »⁄œ)
    proc_fetch: process(clk)
    begin
        if rising_edge(clk) then
            if rst='1' then
                phase     <= '0';
                byte_hi   <= '1';
                pc_base   <= (others => '0');
                instr_reg <= (others => '0');
            else
                if phase='0' then
                    -- SETUP: ¬œ—” »«Ì  »⁄œÌ —«  ‰ŸÌ„ ò‰
                    if byte_hi='1' then
                        pc_base <= pc_val;     -- ‘—Ê⁄ ›çˆ œ” Ê— ÃœÌœ
                    end if;
                    phase <= '1';
                else
                    -- CAPTURE: „ﬁœ«— mem_dout „—»Êÿ »Â ¬œ—” ” «Åù‘œÂ —« À»  ò‰
                    if byte_hi='1' then
                        instr_reg(15 downto 8) <= mem_dout;
                        byte_hi <= '0';
                    else
                        instr_reg(7 downto 0)  <= mem_dout;
                        byte_hi <= '1';
                    end if;
                    phase <= '0';
                end if;
            end if;
        end if;
    end process;

    ----------------------------------------------------------------
    -- Regfile
    u_reg: entity work.regfile8x8
        port map(
            clk      => clk,
            rst      => rst,
            we       => reg_we,
            waddr    => reg_waddr,
            wdata    => reg_wdata,
            raddr_a  => reg_raddr1,
            raddr_b  => reg_raddr2,
            rdata_a  => reg_dout1,
            rdata_b  => reg_dout2
        );

    -- Mirror regs for probes
    proc_mirror: process(clk)
    begin
        if rising_edge(clk) then
            if rst='1' then
                regs_mirror <= (others => (others => '0'));
            elsif reg_we='1' then
                regs_mirror(to_integer(reg_waddr)) <= reg_wdata;
            end if;
        end if;
    end process;

    ----------------------------------------------------------------
    -- ALU / Immediates
    imm8  <= get_imm8(instr_reg);
    off8  <= get_off8(instr_reg);
    alu_a <= reg_dout1;
    alu_b <= reg_dout2 when use_imm='0' else imm8;

    u_alu: entity work.alu
        port map(
            op        => alu_op,
            a         => alu_a,
            b         => alu_b,
            shamt     => reg_dout2,   -- ‘Ì›  «“ rs2
            carry_in  => '0',
            res       => alu_res,
            carry_out => open,
            flags     => alu_flags
        );

    -- Flags
    u_flags: entity work.flags_reg
        port map(
            clk  => clk,
            rst  => rst,
            we   => flags_we,
            din  => alu_flags,
            dout => flags_q
        );

    -- Writeback ( òù”Ìò· »—«Ì ALU-ops)
    reg_wdata <= alu_res;

    ----------------------------------------------------------------
    -- Control
    u_ctrl: entity work.control
        port map(
            instr    => instr_reg,
            flags    => flags_q,

            alu_op   => alu_op,
            reg_we   => reg_we,
            reg_dst  => reg_waddr,
            reg_src1 => reg_raddr1,
            reg_src2 => reg_raddr2,

            mem_we   => mem_we,
            pc_we    => pc_we,
            pc_src   => open,

            use_imm  => use_imm,
            flags_we => flags_we
        );

end architecture;
