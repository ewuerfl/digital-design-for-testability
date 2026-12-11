-- ============================================================
-- Multiplexer14 (2-to-1, 14-bit)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Multiplexer14 is
    port (
        Inp1 : in  std_logic_vector(13 downto 0);
        Inp2 : in  std_logic_vector(13 downto 0);
        Sel  : in  std_logic;
        Outp : out std_logic_vector(13 downto 0)
    );
end entity Multiplexer14;

architecture behav of Multiplexer14 is
begin
    with Sel select
        Outp <= Inp1 when '0',
                Inp2 when others;
end architecture behav;
