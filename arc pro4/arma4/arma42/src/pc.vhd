library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pc is
    port(
        clk      : in  std_logic;
        rst      : in  std_logic;
        load     : in  std_logic;
        pc_next  : in  unsigned(8 downto 0);
        pc_out   : out unsigned(8 downto 0)
    );
end entity;

architecture rtl of pc is
    signal pc_reg : unsigned(8 downto 0) := (others => '0');
begin
    process(clk, rst)
    begin
        if rst = '1' then
            pc_reg <= (others => '0');
        elsif rising_edge(clk) then
            if load = '1' then
                pc_reg <= pc_next;
            else
                pc_reg <= pc_reg + 1;  -- Ý ÈÇíÊí: åÑ Óí˜á +1
            end if;
        end if;
    end process;

    pc_out <= pc_reg;
end architecture;
