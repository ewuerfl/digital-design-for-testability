-- ============================================================
-- TriStateBuffer14 (14-bit tri-state buffer)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity TriStateBuffer14 is
    port (
        input  : in  std_logic_vector(13 downto 0);
        enable : in  std_logic;
        output : out std_logic_vector(13 downto 0)
    );
end entity TriStateBuffer14;

architecture behav of TriStateBuffer14 is
begin
    process(input, enable)
    begin
        if enable = '1' then
            output <= input;
        else
            output <= (others => 'Z');
        end if;
    end process;
end architecture behav;
