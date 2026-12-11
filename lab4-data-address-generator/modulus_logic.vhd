library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MODULUS_LOGIC is
	port( input : in std_logic_vector(13 downto 0);
	        L_reg : in std_logic_vector(13 downto 0);
		Outp : out std_logic_vector(13 downto 0)
	);
end MODULUS_LOGIC;

architecture behav of MODULUS_LOGIC is
begin
     process(input, L_reg) 
       variable i : integer;
       variable L : integer;
       variable o : integer;
     begin
        i := to_integer(unsigned(input));
        L := to_integer(unsigned(L_reg));
        if(L = 0) then
		Outp <= input; -- Linear
        else 
 		o := i mod L;
		Outp <= std_logic_vector(to_unsigned(o,14));
	end if;
      end process;

end behav;