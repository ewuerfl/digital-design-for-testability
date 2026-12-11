-- ============================================================
-- Condition Logic
-- ECE 455 - Project 5 (Fixed from Lab 3)
--
-- s = '1': evaluate cond_code  (normal branch condition)
-- s = '0': evaluate loop_cond  (DO UNTIL termination - inverted)
--
-- ASTAT status bit mapping:
--   status(0) = AZ  (zero)
--   status(1) = AN  (negative)
--   status(2) = AV  (overflow)
--   status(3) = AC  (carry)
--   status(4) = AS  (X sign)
--   status(6) = MV  (MAC overflow)
-- CE = counter expired
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Condition_Logic is
    port (
        cond_code : in  std_logic_vector(3 downto 0);
        loop_cond : in  std_logic_vector(3 downto 0);
        CE        : in  std_logic;
        status    : in  std_logic_vector(7 downto 0);
        s         : in  std_logic;  -- '1' = use cond_code, '0' = use loop_cond
        cond      : out std_logic
    );
end entity Condition_Logic;

architecture behav of Condition_Logic is
begin
    process(cond_code, loop_cond, CE, status, s)
        variable c : std_logic;
    begin
        if (s = '1') then
            case cond_code is
                when "0000" => c := status(0);                              -- EQ
                when "0001" => c := not status(0);                          -- NE
                when "0010" => c := not ((status(1) xor status(2)) or status(0)); -- GT
                when "0011" => c := (status(1) xor status(2)) or status(0); -- LE
                when "0100" => c := status(1) xor status(2);                -- LT
                when "0101" => c := not (status(1) xor status(2));          -- GE
                when "0110" => c := status(2);                              -- AV
                when "0111" => c := not status(2);                          -- NOT AV
                when "1000" => c := status(3);                              -- AC
                when "1001" => c := not status(3);                          -- NOT AC
                when "1010" => c := status(4);                              -- NEG
                when "1011" => c := not status(4);                          -- POS
                when "1100" => c := status(6);                              -- MV
                when "1101" => c := not status(6);                          -- NOT MV
                when "1110" => c := not CE;                                 -- NOT CE
                when "1111" => c := '1';                                    -- Always true
                when others => c := '0';
            end case;
        else  -- s = '0': loop termination condition (inverted sense)
            case loop_cond is
                when "0000" => c := not status(0);                          -- NE
                when "0001" => c := status(0);                              -- EQ
                when "0010" => c := (status(1) xor status(2)) or status(0);-- LE
                when "0011" => c := not ((status(1) xor status(2)) or status(0)); -- GT
                when "0100" => c := not (status(1) xor status(2));          -- GE
                when "0101" => c := status(1) xor status(2);                -- LT
                when "0110" => c := not status(2);                          -- NOT AV
                when "0111" => c := status(2);                              -- AV
                when "1000" => c := not status(3);                          -- NOT AC
                when "1001" => c := status(3);                              -- AC
                when "1010" => c := not status(4);                          -- POS
                when "1011" => c := status(4);                              -- NEG
                when "1100" => c := not status(6);                          -- NOT MV
                when "1101" => c := status(6);                              -- MV
                when "1110" => c := CE;                                     -- CE
                when "1111" => c := '1';                                    -- Always true
                when others => c := '0';
            end case;
        end if;
        cond <= c;  -- assign output (was missing in original)
    end process;
end architecture behav;
