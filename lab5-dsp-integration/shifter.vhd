-- ============================================================
-- Shifter Unit (Barrel Shifter)
-- ECE 455 - Project 5: DSP Integration
--
-- Registers: SI (16-bit input), SE (8-bit shift amount, signed),
--            SR0 (low 16), SR1 (high 16), SB (16-bit)
--
-- Supports: arithmetic shift, logical shift, rotate
-- HI_LO selects which half of 32-bit result
-- pass controls bypass
-- x_in is the extension bit
-- offset(7:0) is the shift amount (signed, from SE)
--
-- s_shifter(3 downto 0):
--   s_shifter(1:0) = input select (00=SI, 01=SR0, 10=DMD)
--   s_shifter(3:2) = output to R bus (00=SR0, 01=SR1)
--
-- load_shifter(2 downto 0):
--   load_shifter(0) = load SI from DMD
--   load_shifter(1) = load SR0/SR1 from barrel result
--   load_shifter(2) = load SB from SR0
--
-- bc_shifter(3 downto 0):
--   bc_shifter(0) = SI -> DMD
--   bc_shifter(1) = SR0 -> DMD
--   bc_shifter(2) = SR1 -> DMD
--   bc_shifter(3) = SB -> DMD
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Shifter is
    port(
        clk          : in  std_logic;
        DMD          : inout std_logic_vector(15 downto 0);
        s_shifter    : in  std_logic_vector(3 downto 0);
        load_shifter : in  std_logic_vector(2 downto 0);
        bc_shifter   : in  std_logic_vector(3 downto 0);
        pass         : in  std_logic;    -- pass mode (OR output)
        x_in         : in  std_logic;    -- extension bit
        HI_LO        : in  std_logic;    -- 0=shift into low, 1=shift into high
        offset       : in  std_logic_vector(7 downto 0);  -- shift amount (signed)
        R_bus        : out std_logic_vector(15 downto 0)
    );
end entity Shifter;

architecture behavioral of Shifter is
    signal SI  : std_logic_vector(15 downto 0) := (others => '0');
    signal SR0 : std_logic_vector(15 downto 0) := (others => '0');
    signal SR1 : std_logic_vector(15 downto 0) := (others => '0');
    signal SB  : std_logic_vector(15 downto 0) := (others => '0');

    signal shift_in   : std_logic_vector(15 downto 0);
    signal shift_amt  : integer range -128 to 127;
    signal result_32  : std_logic_vector(31 downto 0);
    signal ext_input  : std_logic_vector(31 downto 0);

begin
    -- Input mux for shifter
    shift_in <= SI              when s_shifter(1 downto 0) = "00" else
                SR0             when s_shifter(1 downto 0) = "01" else
                DMD             when s_shifter(1 downto 0) = "10" else
                SI;

    shift_amt <= to_integer(signed(offset));

    -- Build 32-bit extended input
    ext_input <= (15 downto 0 => x_in) & shift_in when HI_LO = '0' else
                 shift_in & (15 downto 0 => x_in);

    -- Barrel shift: positive = left, negative = right
    process(ext_input, shift_amt, HI_LO)
        variable v32 : std_logic_vector(31 downto 0);
    begin
        v32 := ext_input;
        if shift_amt > 0 then
            v32 := std_logic_vector(shift_left(unsigned(v32), shift_amt));
        elsif shift_amt < 0 then
            -- Arithmetic right shift
            v32 := std_logic_vector(shift_right(signed(v32), -shift_amt));
        end if;
        result_32 <= v32;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if load_shifter(0) = '1' then SI <= DMD; end if;
            if load_shifter(1) = '1' then
                SR0 <= result_32(15 downto 0);
                SR1 <= result_32(31 downto 16);
            end if;
            if load_shifter(2) = '1' then SB <= SR0; end if;
        end if;
    end process;

    -- R bus output
    R_bus <= SR0 when s_shifter(3 downto 2) = "00" else SR1;

    -- DMD bus output
    DMD <= SI  when bc_shifter(0) = '1' else
           SR0 when bc_shifter(1) = '1' else
           SR1 when bc_shifter(2) = '1' else
           SB  when bc_shifter(3) = '1' else
           (others => 'Z');

end architecture behavioral;
