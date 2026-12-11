library ieee;
use ieee.std_logic_1164.all;

entity MACRegister is
    port(
        D_in  : in  std_logic_vector(31 downto 0);
        load  : in  std_logic;
        clk   : in  std_logic;
        D_out : out std_logic_vector(31 downto 0)
    );
end MACRegister;

architecture behav of MACRegister is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if load = '1' then
                D_out <= D_in;
            end if;
        end if;
    end process;
end behav;
