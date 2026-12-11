library ieee;
use ieee.std_logic_1164.all;

entity MUX4to1 is
	port( Inp1, Inp2 , Inp3, Inp4: in std_logic_vector(13 downto 0);
		Sel : in std_logic_vector(1 downto 0);
		Outp : out std_logic_vector(13 downto 0)
	);
end MUX4to1;

architecture behav of MUX4to1 is
begin
		
		Outp <= Inp1 when Sel = "00";
			
		Outp <= Inp2 when Sel = "01";
 		
		Outp <= Inp3 when Sel = "10";

		Outp <= Inp4 when Sel = "11";
end behav;