library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity MAC_tb_clean is
end MAC_tb_clean;

architecture behav of MAC_tb_clean is
    component MAC
        port(
            CLK     : in    std_logic;
            Load    : in    std_logic_vector(5 downto 0);
            Sel     : in    std_logic_vector(7 downto 0);
            AMF     : in    std_logic_vector(4 downto 0);
            CI      : in    std_logic;
            En      : in    std_logic_vector(3 downto 0);
            mac_out : out   std_logic_vector(31 downto 0);
            HEX0    : out   std_logic_vector(6 downto 0)
        );
    end component;
    
    signal CLK     : std_logic := '0';
    signal Load    : std_logic_vector(5 downto 0) := (others => '0');
    signal Sel     : std_logic_vector(7 downto 0) := (others => '0');
    signal AMF     : std_logic_vector(4 downto 0) := (others => '0');
    signal CI      : std_logic := '0';
    signal En      : std_logic_vector(3 downto 0) := (others => '0');
    signal mac_out : std_logic_vector(31 downto 0);
    signal HEX0    : std_logic_vector(6 downto 0);
    
    constant CLK_PERIOD : time := 20 ns;
    
begin
    uut: MAC port map (
        CLK => CLK,
        Load => Load,
        Sel => Sel,
        AMF => AMF,
        CI => CI,
        En => En,
        mac_out => mac_out,
        HEX0 => HEX0
    );
    
    clk_process: process
    begin
        CLK <= '0';
        wait for CLK_PERIOD/2;
        CLK <= '1';
        wait for CLK_PERIOD/2;
    end process;
    
    stim_proc: process
    begin
        Load <= "000000";
        Sel  <= "00000000";
        AMF  <= "00000";
        CI   <= '0';
        En   <= "0000";
        
        wait for 200 ns;
        wait;
    end process;
    
end behav;
