library ieee;
use ieee.std_logic_1164.all;
entity TRIBUF14 is
  port( input : in std_logic_vector(13 downto 0);
        enable : in std_logic;
        output : out std_logic_vector(13 downto 0));
end TRIBUF14;

architecture behav of TRIBUF14 is
  begin
    process( input, enable)
      begin
      if(enable = '1') then
          output <= input;
      else
          output <= "ZZZZZZZZZZZZZZ";
      end if;
    end process;
end behav;
