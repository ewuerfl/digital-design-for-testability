-- ============================================================
-- Register14 (14-bit clocked register)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Register14 is
    port (
        Inp   : in  std_logic_vector(13 downto 0);
        Load  : in  std_logic;
        Clk   : in  std_logic;
        reset : in  std_logic;
        Outp  : out std_logic_vector(13 downto 0)
    );
end entity Register14;

architecture behav of Register14 is
begin
    process(Clk)
    begin
        if rising_edge(Clk) then
            if reset = '1' then
                Outp <= (others => '0');
            elsif Load = '1' then
                Outp <= Inp;
            end if;
        end if;
    end process;
end architecture behav;
