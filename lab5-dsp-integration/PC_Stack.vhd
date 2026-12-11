-- ============================================================
-- PC Stack (14-bit x 16 deep)
-- ECE 455 - Project 5 (Fixed from Lab 3)
-- Stores return addresses for subroutines and top-of-loop addrs
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity PC_Stack is
    port (
        clk       : in  std_logic;
        data_in   : in  std_logic_vector(13 downto 0);
        data_out  : out std_logic_vector(13 downto 0);
        push      : in  std_logic;
        pop       : in  std_logic;
        reset     : in  std_logic;
        overflow  : out std_logic;
        underflow : out std_logic
    );
end entity PC_Stack;

architecture behav of PC_Stack is
    type stack_mem_t is array(0 to 15) of std_logic_vector(13 downto 0);
    signal stack_mem : stack_mem_t := (others => (others => '0'));
    signal index : integer range 0 to 16 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            underflow <= '0';
            overflow  <= '0';
            if reset = '1' then
                index    <= 0;
                stack_mem <= (others => (others => '0'));
            elsif pop = '1' then
                if index = 0 then
                    underflow <= '1';
                else
                    data_out <= stack_mem(index - 1);
                    index    <= index - 1;
                end if;
            elsif push = '1' then
                if index = 16 then
                    overflow <= '1';
                else
                    stack_mem(index) <= data_in;
                    index            <= index + 1;
                end if;
            end if;
        end if;
    end process;
end architecture behav;
