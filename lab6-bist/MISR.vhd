

library ieee;
use ieee.std_logic_1164.all;

entity MISR is
    port(
        Clk      : in  std_logic;
        Reset    : in  std_logic;  
        Data_in  : in  std_logic_vector(20 downto 0);
        Data_out : out std_logic_vector(20 downto 0)
    );
end MISR;

architecture behav of MISR is
    signal reg : std_logic_vector(20 downto 0);
begin

    process(Clk)
        variable feedback : std_logic;
        variable next_reg : std_logic_vector(20 downto 0);
    begin
        if rising_edge(Clk) then
            if Reset = '1' then

                reg <= (others => '0');
            else

                feedback := reg(20) xor reg(1);

                next_reg := reg(19 downto 0) & feedback;
                next_reg := next_reg xor Data_in;

                reg <= next_reg;
            end if;
        end if;
    end process;

    Data_out <= reg;

end behav;
