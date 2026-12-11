-- ============================================================
-- Next Address Mux (4-to-1, 14-bit)
-- ECE 455 - Project 5 (Fixed from Lab 3)
--
-- Sel "00" = Inp1 (Interrupt address)
-- Sel "01" = Inp2 (PC Stack top - loop back / return)
-- Sel "10" = Inp3 (PC+1 - sequential / exit loop)
-- Sel "11" = Inp4 (IR Jump address)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity Next_Address_Mux is
    port (
        Inp1 : in  std_logic_vector(13 downto 0);
        Inp2 : in  std_logic_vector(13 downto 0);
        Inp3 : in  std_logic_vector(13 downto 0);
        Inp4 : in  std_logic_vector(13 downto 0);
        Sel  : in  std_logic_vector(1 downto 0);
        Outp : out std_logic_vector(13 downto 0)
    );
end entity Next_Address_Mux;

architecture behav of Next_Address_Mux is
begin
    with Sel select
        Outp <= Inp1 when "00",
                Inp2 when "01",
                Inp3 when "10",
                Inp4 when others;
end architecture behav;
