-- ============================================================
-- Next Address Selector
-- ECE 455 - Project 5 (Fixed from Lab 3)
--
-- Decodes instruction bits directly (your original approach):
--   Inst(23:19) = "00011" → Conditional Jump
--   Inst(23:18) = "000101"→ DO UNTIL (last instruction check)
--   default              → Sequential (PC + 1)
--
-- add_sel encoding:
--   "00" = Interrupt address
--   "01" = PC Stack top (loop back / return)
--   "10" = PC + 1 (sequential / exit loop)
--   "11" = IR Jump address (direct jump target)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Next_Address_Selector is
    port (
        rs       : in  std_logic;
        cond     : in  std_logic;
        Inst     : in  std_logic_vector(23 downto 0);
        LastInst : in  std_logic;
        add_sel  : out std_logic_vector(1 downto 0)
    );
end entity Next_Address_Selector;

architecture behav of Next_Address_Selector is
begin
    process(rs, Inst, cond, LastInst)
        variable s : std_logic_vector(1 downto 0);
    begin
        if rs = '1' then
            s := "00";  -- reset: go to interrupt/reset vector
        elsif Inst(23 downto 19) = "00011" then
            -- Conditional Jump
            if cond = '1' then
                s := "11";  -- jump to IR address
            else
                s := "10";  -- fall through PC+1
            end if;
        elsif Inst(23 downto 18) = "000101" then
            -- DO UNTIL: check if at last instruction of loop
            if LastInst = '1' then
                if cond = '1' then
                    s := "10";  -- exit loop: PC+1
                else
                    s := "01";  -- loop back: PC Stack top
                end if;
            else
                s := "10";  -- still inside loop: PC+1
            end if;
        else
            s := "10";  -- sequential: PC+1
        end if;
        add_sel <= s;
    end process;
end architecture behav;
