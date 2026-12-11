-- ============================================================
-- Testbench: tb_final_dsp
-- ECE 455 - Project 5: DSP Integration
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_final_dsp is
end entity tb_final_dsp;

architecture sim of tb_final_dsp is
    signal clk_tb : std_logic := '0';
    signal rs_tb  : std_logic := '1';
    signal R_tb   : std_logic_vector(15 downto 0);

    constant CLK_PERIOD : time := 20 ns;

    component final_dsp
        port(
            clk : in    std_logic;
            rs  : in    std_logic;
            R   : inout std_logic_vector(15 downto 0)
        );
    end component;

begin
    DUT: final_dsp port map(
        clk => clk_tb,
        rs  => rs_tb,
        R   => R_tb
    );

    -- Clock: 50 MHz
    clk_tb <= not clk_tb after CLK_PERIOD / 2;

    -- Stimulus
    process
    begin
        rs_tb <= '1';
        wait for CLK_PERIOD * 3;
        rs_tb <= '0';
        wait for CLK_PERIOD * 30;
        report "Simulation complete. Check PMA, PMD, DMD, R on waveform.";
        wait;
    end process;

end architecture sim;
