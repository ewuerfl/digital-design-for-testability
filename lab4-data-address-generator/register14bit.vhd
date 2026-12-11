library ieee;
use ieee.std_logic_1164.all;

entity REG14 is
    port(
        input         : in  std_logic_vector(13 downto 0);
        Load, Clk, reset : in std_logic;
        Outp        : out std_logic_vector(13 downto 0)
    );
end entity REG14;

architecture behav of REG14 is
begin
    process(Clk, reset)
    begin
        if reset = '1' then
            Outp <= (others => '0');        
        elsif rising_edge(Clk) then         
            if Load = '1' then              
                Outp <= input;                
            end if;
        end if;
    end process;
end behav;
