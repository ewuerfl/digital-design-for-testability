library ieee;
use ieee.std_logic_1164.all;

entity MUX2to1 is
	port( Inp1, Inp2 : in std_logic_vector(13 downto 0);
		Sel : in std_logic;
		Outp : out std_logic_vector(13 downto 0)
	);
end MUX2to1;

architecture behav of MUX2to1 is
begin
	Outp <= Inp1 when Sel = '0';
	Outp <= Inp2 when Sel = '1';
end behav;
