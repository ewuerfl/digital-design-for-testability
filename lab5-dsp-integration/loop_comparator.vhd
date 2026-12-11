-- ============================================================
-- Loop Comparator
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- Compares current PC against last instruction addr in loop stack
-- isLast = '1' when PC == last_inst
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity loop_comparator is
    port (
        next_inst : in  std_logic_vector(13 downto 0);
        last_inst : in  std_logic_vector(13 downto 0);
        clk       : in  std_logic;
        isLast    : out std_logic
    );
end entity loop_comparator;

architecture behav of loop_comparator is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if next_inst = last_inst then
                isLast <= '1';
            else
                isLast <= '0';
            end if;
        end if;
    end process;
end architecture behav;
