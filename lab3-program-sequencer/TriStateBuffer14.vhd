library ieee;
use ieee.std_logic_1164.all;
entity TriStateBuffer14 is
  port( input : in std_logic_vector(13 downto 0);
        enable : in std_logic;
        output : out std_logic_vector(13 downto 0));
end TriStateBuffer14;

architecture behav of tristate_buffer16 is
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
