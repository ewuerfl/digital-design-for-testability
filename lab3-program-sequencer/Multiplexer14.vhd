library ieee;
use ieee.std_logic_1164.all;

Component Multiplexer14 is
	port( Inp1, Inp2 : in std_logic_vector(13 downto 0);
		Sel : in std_logic;
		Outp : out std_logic_vector(13 downto 0);
	);
end Component Multiplexer14;

architecture behav of Multiplexer14 is
begin
	with Sel select
		
		Outp <= Inp1 when "0",
			
		Outp <= Inp2 when "1";
end behav;
