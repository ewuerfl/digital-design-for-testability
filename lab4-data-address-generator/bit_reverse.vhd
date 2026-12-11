library ieee;
use ieee.std_logic_1164.all;
 
entity BIT_REVERSE is
    port (
        input  : in  std_logic_vector(13 downto 0);  -- incoming address
        en     : in  std_logic;                        -- '1' = reverse bits
        output : out std_logic_vector(13 downto 0)    -- outgoing address
    );
end entity BIT_REVERSE;
 
architecture behavioral of BIT_REVERSE is
begin
    process(input, en)
        variable i : integer;
    begin
        if (en = '1') then
            -- Reverse all 14 bits: bit 0 <-> bit 13, bit 1 <-> bit 12, etc.
            for i in 0 to 13 loop
                output(13 - i) <= input(i);
            end loop;
        else
            -- Pass-through: no reversal
            output <= input;
        end if;
    end process;
end architecture behavioral;
