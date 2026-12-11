library ieee;
use ieee.std_logic_1164.all;

Component Next_Address_Mux is
	port( Inp1, Inp2, Inp3, Inp4 : in std_logic_vector(13 downto 0);
		Sel : in std_logic_vector(1 downto 0);
		Outp : out std_logic_vector(13 downto 0)
	);
end Component Next_Address_Mux;

architecture behav of Next_Address_Mux is
begin
	with Sel select
		
		Outp <= Inp1 when "00",
			
		Outp <= Inp2 when "01",
			
		Outp <= Inp3 when "10",
			
		Outp <= Inp4 when "11";s
end behav;
