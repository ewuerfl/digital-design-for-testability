library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity ALU_tb is
end ALU_tb;

architecture behav of ALU_tb is
    component ALU
        port(
            CLK     : in    std_logic;
            Load    : in    std_logic_vector(5 downto 0);
            Sel     : in    std_logic_vector(7 downto 0);
            DMD, R  : inout std_logic_vector(15 downto 0);
            PMD     : in    std_logic_vector(23 downto 0);
            AMF     : in    std_logic_vector(4 downto 0);
            CI      : in    std_logic;
            En      : in    std_logic_vector(3 downto 0);
            AZ, AN, AC, AV, AS : out std_logic;
            alu_out : inout std_logic_vector(15 downto 0);
            HEX0    : out std_logic_vector(6 downto 0)
        );
    end component;
    
    signal CLK     : std_logic := '0';
    signal Load    : std_logic_vector(5 downto 0) := (others => '0');
    signal Sel     : std_logic_vector(7 downto 0) := (others => '0');
    signal DMD     : std_logic_vector(15 downto 0);
    signal R       : std_logic_vector(15 downto 0);
    signal PMD     : std_logic_vector(23 downto 0) := (others => '0');
    signal AMF     : std_logic_vector(4 downto 0) := (others => '0');
    signal CI      : std_logic := '0';
    signal En      : std_logic_vector(3 downto 0) := (others => '0');
    signal AZ, AN, AC, AV, AS : std_logic;
    signal alu_out : std_logic_vector(15 downto 0);
    signal HEX0    : std_logic_vector(6 downto 0);
    
    constant CLK_PERIOD : time := 20 ns;
    
begin
    uut: ALU port map (
        CLK => CLK, Load => Load, Sel => Sel,
        DMD => DMD, R => R, PMD => PMD,
        AMF => AMF, CI => CI, En => En,
        AZ => AZ, AN => AN, AC => AC, AV => AV, AS => AS,
        alu_out => alu_out, HEX0 => HEX0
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
