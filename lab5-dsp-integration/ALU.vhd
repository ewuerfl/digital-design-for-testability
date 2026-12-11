-- ============================================================
-- ALU (Top Level)
-- ECE 455 - Project 5: DSP Integration
--
-- Adapted from Lab 1 ALU.vhd:
--   - Same MUX structure and component hierarchy as Lab 1
--   - ALUKernel: combinational, AMF="10011"(X+Y), "10111"(X-Y)
--   - Removed: hardcoded register values, state machine, HEX display
--   - Added: registers load from DMD bus via controller Load signals
--            controller drives Sel and En signals
--
-- MUX structure (identical to Lab 1):
--   MUX1: AX0 / AX1       → S3   (Sel1: X input reg select)
--   MUX2: S3  / R_bus     → S4   (Sel2: X from reg or feedback)
--   MUX3: AY0 / AY1       → S8   (Sel3: Y input reg select)
--   MUX4: S8  / R_bus     → S10  (Sel4: Y from reg or feedback)
--   CORE: ALUKernel(S4,S10)→ S12 (result)
--   MUX5: S12 / R_bus     → S13  (Sel5: AR input select)
--   AR:   register S13    → AR_o (Load_AR)
--   AF:   register S12    → AF_o (Load_AF)
--   E3:   TriState AR_o   → R_bus (En_AR)
--   E4:   TriState AF_o   → R_bus (En_AF)
--
-- Control signals from Controller:
--   Load(0)=Load_AX0  Load(1)=Load_AX1
--   Load(2)=Load_AY0  Load(3)=Load_AY1
--   Load(4)=Load_AR   Load(5)=Load_AF
--   Sel(0)=Sel1  Sel(1)=Sel2  Sel(2)=Sel3
--   Sel(3)=Sel4  Sel(4)=Sel5
--   En(0)=En_AR  En(1)=En_AF
--   En(2)=En_AX0_DMD  En(3)=En_AR_DMD
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity ALU is
    port (
        CLK  : in    std_logic;
        Load : in    std_logic_vector(5 downto 0);
        Sel  : in    std_logic_vector(4 downto 0);
        En   : in    std_logic_vector(3 downto 0);
        AMF  : in    std_logic_vector(4 downto 0);
        CI   : in    std_logic;
        DMD  : inout std_logic_vector(15 downto 0);
        R    : inout std_logic_vector(15 downto 0);
        AZ, AN, AC, AV, AS : out std_logic
    );
end entity ALU;

architecture struct of ALU is

    -- Internal register outputs
    signal AX0_o, AX1_o : std_logic_vector(15 downto 0);
    signal AY0_o, AY1_o : std_logic_vector(15 downto 0);
    signal AR_o, AF_o   : std_logic_vector(15 downto 0);

    -- MUX intermediate signals (same names as Lab 1)
    signal S3, S4, S8, S10, S12, S13 : std_logic_vector(15 downto 0);

    -- R bus (internal)
    signal R_bus : std_logic_vector(15 downto 0);

    -- Load signals unpacked
    signal Load_AX0, Load_AX1 : std_logic;
    signal Load_AY0, Load_AY1 : std_logic;
    signal Load_AR,  Load_AF  : std_logic;

    -- Sel signals unpacked
    signal Sel1_b, Sel2_b, Sel3_b, Sel4_b, Sel5_b : std_logic;

    -- En signals unpacked
    signal En_AR, En_AF         : std_logic;
    signal En_AX0_DMD, En_AR_DMD: std_logic;

begin
    -- Unpack control signals
    Load_AX0    <= Load(0);
    Load_AX1    <= Load(1);
    Load_AY0    <= Load(2);
    Load_AY1    <= Load(3);
    Load_AR     <= Load(4);
    Load_AF     <= Load(5);

    Sel1_b      <= Sel(0);
    Sel2_b      <= Sel(1);
    Sel3_b      <= Sel(2);
    Sel4_b      <= Sel(3);
    Sel5_b      <= Sel(4);

    En_AR       <= En(0);
    En_AF       <= En(1);
    En_AX0_DMD  <= En(2);
    En_AR_DMD   <= En(3);

    -- Input registers: load from DMD bus
    REG_AX0 : entity work.ALURegister
        port map(D_in => DMD, load => Load_AX0, clk => CLK, D_out => AX0_o);

    REG_AX1 : entity work.ALURegister
        port map(D_in => DMD, load => Load_AX1, clk => CLK, D_out => AX1_o);

    REG_AY0 : entity work.ALURegister
        port map(D_in => DMD, load => Load_AY0, clk => CLK, D_out => AY0_o);

    REG_AY1 : entity work.ALURegister
        port map(D_in => DMD, load => Load_AY1, clk => CLK, D_out => AY1_o);

    -- MUX structure (identical to Lab 1)
    MUX1 : entity work.Multiplexer
        port map(M_in1 => AX0_o, M_in2 => AX1_o, Sel => Sel1_b, M_out => S3);

    MUX2 : entity work.Multiplexer
        port map(M_in1 => S3, M_in2 => R_bus, Sel => Sel2_b, M_out => S4);

    MUX3 : entity work.Multiplexer
        port map(M_in1 => AY0_o, M_in2 => AY1_o, Sel => Sel3_b, M_out => S8);

    MUX4 : entity work.Multiplexer
        port map(M_in1 => S8, M_in2 => R_bus, Sel => Sel4_b, M_out => S10);

    -- ALU Kernel (combinational, from Lab 1)
    CORE : entity work.ALUKernel
        port map(
            X   => S4,
            Y   => S10,
            CI  => CI,
            AMF => AMF,
            R   => S12,
            AZ  => AZ,
            AN  => AN,
            AC  => AC,
            AV  => AV,
            AS  => AS
        );

    MUX5 : entity work.Multiplexer
        port map(M_in1 => S12, M_in2 => R_bus, Sel => Sel5_b, M_out => S13);

    -- Output registers (same as Lab 1)
    REG_AR : entity work.ALURegister
        port map(D_in => S13, load => Load_AR, clk => CLK, D_out => AR_o);

    REG_AF : entity work.ALURegister
        port map(D_in => S12, load => Load_AF, clk => CLK, D_out => AF_o);

    -- Tri-state buffers to R bus (same as Lab 1)
    E3 : entity work.TriStateBuffer
        port map(T_in => AR_o, En => En_AR, T_out => R_bus);

    E4 : entity work.TriStateBuffer
        port map(T_in => AF_o, En => En_AF, T_out => R_bus);

    -- Drive R output
    R <= R_bus;

    -- Tri-state buffers to DMD bus (for reading registers back)
    DMD <= AX0_o when En_AX0_DMD = '1' else
           AR_o  when En_AR_DMD  = '1' else
           (others => 'Z');

end architecture struct;
