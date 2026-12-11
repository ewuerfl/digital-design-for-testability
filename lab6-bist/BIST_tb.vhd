
library ieee;
use ieee.std_logic_1164.all;

entity BIST_tb is
end BIST_tb;

architecture sim of BIST_tb is


    constant CLK_PERIOD : time := 20 ns;

    signal Clk   : std_logic := '0';
    signal Reset : std_logic := '0';
    signal Stop  : std_logic := '0';
    signal Match : std_logic;

begin

    UUT : entity work.BIST_top
        port map(
            Clk   => Clk,
            Reset => Reset,
            Stop  => Stop,
            Match => Match
        );


    Clk <= not Clk after CLK_PERIOD / 2;


    process
    begin

        Reset <= '1';
        wait for CLK_PERIOD * 2;
        Reset <= '0';

        wait for CLK_PERIOD * 20;

        Stop <= '1';
        wait for CLK_PERIOD * 2;

        Stop  <= '0';
        Reset <= '1';
        wait for CLK_PERIOD * 2;
        Reset <= '0';

        wait for CLK_PERIOD * 20;

        Stop <= '1';
        wait for CLK_PERIOD * 2;


        wait;

    end process;

end sim;
