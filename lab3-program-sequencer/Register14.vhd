library ieee;
use ieee.std_logic_1164.all;

entity Register14 is
	port( Inp : in std_logic_vector(13 downto 0);
		Load, Clk, reset : in std_logic;
		Outp : out std_logic_vector(13 downto 0)
	);
end entity Register1

architecture behav of Register14 is
begin
	process(Load, reset)
	variable Stored : std_logic_vector(13 downto 0);
	begin
		if(reset = '1') then
			Stored := (other => "0");
		elseif (Load = '1') then
				Stored := input;
		end if;
			Outp <= Stored;
end process;
end behav;

