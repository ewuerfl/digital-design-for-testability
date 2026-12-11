library ieee;
use ieee.std_logic_1164.all;

entity tb_ALU_top_button is
end entity;

architecture sim of tb_ALU_top_button is
    signal CLOCK_50 : std_logic := '0';
    signal KEY0     : std_logic := '1';  -- not pressed (active-low)
    signal HEX0     : std_logic_vector(6 downto 0);

    constant CLK_PERIOD : time := 20 ns; -- 50 MHz
begin
    -- DUT
    UUT : entity work.ALU_top_button
        port map(
            CLOCK_50 => CLOCK_50,
            KEY0     => KEY0,
            HEX0     => HEX0
        );

    -- 50 MHz clock
    clk_proc : process
    begin
        while true loop
            CLOCK_50 <= '0';
            wait for CLK_PERIOD/2;
            CLOCK_50 <= '1';
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    -- Stimulus: 3 clean presses (no bounce)
    stim_proc : process
    begin
        -- settle
        KEY0 <= '1';
        wait for 200 ns;

        -- PRESS #1
        KEY0 <= '0';          -- press
        wait for 500 ns;      -- hold low long enough to be sampled through 2 FFs
        KEY0 <= '1';          -- release
        wait for 500 ns;

        -- PRESS #2
        KEY0 <= '0';
        wait for 500 ns;
        KEY0 <= '1';
        wait for 500 ns;

        -- PRESS #3
        KEY0 <= '0';
        wait for 500 ns;
        KEY0 <= '1';
        wait for 500 ns;

        -- done
        wait for 2 us;
        wait;
    end process;

end architecture;
