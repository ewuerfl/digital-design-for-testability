-- ============================================================
-- Increment (PC + 1)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity increment is
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        En       : in  std_logic;
        pc_in    : in  std_logic_vector(13 downto 0);
        incr_out : out std_logic_vector(13 downto 0)
    );
end entity increment;

architecture behav of increment is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                incr_out <= (others => '0');
            elsif En = '1' then
                incr_out <= std_logic_vector(unsigned(pc_in) + 1);
            end if;
        end if;
    end process;
end architecture behav;
