library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
 
entity ADD is
    port (
        I_reg  : in  std_logic_vector(13 downto 0);  -- current I register value
        M_reg  : in  std_logic_vector(13 downto 0);  -- modify offset (signed)
        result : out std_logic_vector(13 downto 0)   -- I + M (14-bit result)
    );
end entity ADD;
 
architecture behavioral of ADD is
begin
 
    result <= std_logic_vector(
                  signed(I_reg) + signed(M_reg)
              );
end architecture behavioral;