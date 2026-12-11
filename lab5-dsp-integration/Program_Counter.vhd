-- ============================================================
-- Program Counter (14-bit)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Program_Counter is
    port (
        clk    : in  std_logic;
        rs     : in  std_logic;
        input  : in  std_logic_vector(13 downto 0);
        output : out std_logic_vector(13 downto 0)
    );
end entity Program_Counter;

architecture behav of Program_Counter is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rs = '1' then
                output <= (others => '0');
            else
                output <= input;
            end if;
        end if;
    end process;
end architecture behav;
