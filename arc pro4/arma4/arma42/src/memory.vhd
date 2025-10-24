library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memory is
    port(
        clk  : in  std_logic;
        addr : in  unsigned(8 downto 0);
        din  : in  std_logic_vector(7 downto 0);
        dout : out std_logic_vector(7 downto 0);
        we   : in  std_logic
    );
end entity;

architecture rtl of memory is
    type mem_t is array(0 to 511) of std_logic_vector(7 downto 0);

    -- ÈÑäÇãå ÊÓÊ:
    -- 0 : ADDI R1, #5       (21 05)
    -- 2 : INC  R1           (A0 A0)
    -- 4 : CMP  R1, #6       (40 06)
    -- 6 : BZ   +2           (E0 02)  --> ÇÑ Z=1¡ MOV ÈÚÏí ÇÓ˜ ãíÔæÏ
    -- 8 : MOV  R2, R1       (30 20)
    -- 10: BR   +4           (D0 04)  --> ÇÒ Ñæí MOV ÈÚÏí ÈÑ
    -- 12: MOV  R3, R0       (30 30)  --> ÇÑ BR ÏÑÓÊ ÈÇÔÏ ÇÌÑÇ äãíÔæÏ
    -- 14: NOP               (00 00)
    signal ram : mem_t := (
        0  => x"21",  1  => x"05",   -- ADDI R1, #5
        2  => x"A0",  3  => x"A0",   -- INC R1
        4  => x"40",  5  => x"06",   -- CMP R1, #6
        6  => x"E0",  7  => x"02",   -- BZ +2
        8  => x"30",  9  => x"20",   -- MOV R2, R1
        10 => x"D0", 11 => x"04",    -- BR +4
        12 => x"30", 13 => x"30",    -- MOV R3, R0
        14 => x"00", 15 => x"00",    -- NOP
        others => (others => '0')
    );
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                ram(to_integer(addr)) <= din;
            end if;
            dout <= ram(to_integer(addr));
        end if;
    end process;
end architecture;
