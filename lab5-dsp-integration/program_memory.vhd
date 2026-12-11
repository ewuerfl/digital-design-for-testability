-- ============================================================
-- Program Memory
-- ECE 455 - Project 5: DSP Integration
-- Fixed: corrected SI instruction binary (4B6A38 not 4B5238)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity program_memory is
    port (
        clk : in  std_logic;
        PMA : in  std_logic_vector(13 downto 0);
        PMD : out std_logic_vector(23 downto 0)
    );
end entity program_memory;

architecture behavioral of program_memory is
    type mem_array is array (0 to 15) of std_logic_vector(23 downto 0);
    signal memory : mem_array := (
        -- Instruction format for Load Immediate (type 0100):
        --   PMD[23:20]=0100, PMD[19:4]=data(16bit), PMD[3:0]=DREG
        -- DREG encoding: 0000=AX0,0001=AX1,0010=MX0,0011=MX1,
        --                0100=AY0,0101=AY1,0110=MY0,0111=MY1,1110=SI
        0  => "010000000000000000100000",  -- AX0=2  (0x400020) dreg=0000
        1  => "010000000000000000110101",  -- AY1=3  (0x400035) dreg=0101
        2  => "010000000000000001000010",  -- MX0=4  (0x400042) dreg=0010
        3  => "010000000000000000100111",  -- MY1=2  (0x400027) dreg=0111
        4  => "010010110110101000111110",  -- SI=B6A3 (0x4B6A3E) dreg=1110
        -- Compute instructions (type 0010):
        --   ALU: AR=AX0+AY1  (0x2A68A0) bit17=1 -> ALU
        --   MAC: MR0=MX0*MY1 (0x2828B0) bit17=0 -> MAC
        5  => "001010100110100010100000",  -- AR=AX0+AY1  (0x2A68A0)
        6  => "001010000010100010110000",  -- MR0=MX0*MY1 (0x2828B0)
        -- Shifter (type 0000, non-zero offset):
        7  => "000011110000000011111011",  -- SR=Lshift(-5) (0x0F00FB)
        -- Idle
        8  => "000000101000000000000000",  -- Idle (0x028000)
        9  => "000000101000000000000000",
        10 => "000000101000000000000000",
        11 => "000000101000000000000000",
        12 => "000000101000000000000000",
        13 => "000000101000000000000000",
        14 => "000000101000000000000000",
        15 => "000000101000000000000000"
    );
begin
    process(clk)
    begin
        if rising_edge(clk) then
            PMD <= memory(to_integer(unsigned(PMA(3 downto 0))));
        end if;
    end process;
end architecture behavioral;
