

library ieee;
use ieee.std_logic_1164.all;

entity LFSR is
    port(
        Clk   : in  std_logic;
        Reset : in  std_logic;  
        Stop  : in  std_logic;  
        Data  : out std_logic_vector(37 downto 0)
    );
end LFSR;

architecture behav of LFSR is
    signal reg : std_logic_vector(37 downto 0);
begin

    process(Clk)
        variable feedback : std_logic;
    begin
        if rising_edge(Clk) then
            if Reset = '1' then
                
                reg <= (others => '1');
            elsif Stop = '0' then
                
                feedback := reg(37) xor reg(5) xor reg(4) xor reg(0);

               
                reg <= reg(36 downto 0) & feedback;
            end if;
        end if;
    end process;

    Data <= reg;

end behav;
