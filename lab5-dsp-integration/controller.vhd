-- ============================================================
-- Controller (Instruction Decoder)
-- ECE 455 - Project 5: DSP Integration
--
-- Instruction type (PMD[23:20]):
--   "0100" = Load Immediate
--   "0010" = ALU / MAC Compute
--   "0000" = Shifter / Sequencer / Idle
--
-- DREG encoding PMD[3:0] (ADSP-21XX standard):
--   0000=AX0  0001=AX1  0010=MX0  0011=MX1
--   0100=AY0  0101=AY1  0110=MY0  0111=MY1
--   1110=SI
--
-- ALU vs MAC distinction (for "0010" compute):
--   PMD[17]='1' -> ALU operation  (e.g. AR = AX0 + AY1)
--   PMD[17]='0' -> MAC operation  (e.g. MR0 = MX0 * MY1)
--
-- ALU operand select for AR = AX0 + AY1:
--   X = AX0: Sel1=0 (AX0/AX1 mux), Sel2=0 (no Rbus feedback)
--   Y = AY1: Sel3=1 (AY0/AY1 mux), Sel4=0 (no Rbus feedback)
--   dest=AR: Sel5=0, Load_AR=1, En_AR=1 (drive AR to R bus)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity controller is
    port (
        clk          : in    std_logic;
        PMD          : in    std_logic_vector(23 downto 0);
        DMD          : inout std_logic_vector(15 downto 0);
        ALU_Load     : out   std_logic_vector(5 downto 0);
        ALU_Sel      : out   std_logic_vector(4 downto 0);
        ALU_En       : out   std_logic_vector(3 downto 0);
        ALU_AMF      : out   std_logic_vector(4 downto 0);
        ALU_CI       : out   std_logic;
        MAC_Load     : out   std_logic_vector(7 downto 0);
        MAC_Sel      : out   std_logic_vector(10 downto 0);
        MAC_En       : out   std_logic_vector(5 downto 0);
        MAC_AMF      : out   std_logic_vector(4 downto 0);
        SHF_Load     : out   std_logic_vector(2 downto 0);
        SHF_Sel      : out   std_logic_vector(3 downto 0);
        SHF_En       : out   std_logic_vector(3 downto 0);
        SHF_offset   : out   std_logic_vector(7 downto 0);
        SHF_HI_LO    : out   std_logic;
        SHF_pass     : out   std_logic;
        SHF_x_in     : out   std_logic;
        SEQ_AddJump  : out   std_logic_vector(13 downto 0);
        SEQ_AddTC    : out   std_logic_vector(17 downto 0)
    );
end entity controller;

architecture behavioral of controller is
    signal instr_type : std_logic_vector(3 downto 0);
    signal dreg       : std_logic_vector(3 downto 0);  -- 4 bits per ADSP-21XX
    signal imm_data   : std_logic_vector(15 downto 0);
begin
    instr_type <= PMD(23 downto 20);
    dreg       <= PMD(3 downto 0);     -- FIXED: 4-bit DREG field
    imm_data   <= PMD(19 downto 4);

    SEQ_AddJump <= PMD(13 downto 0);
    SEQ_AddTC   <= PMD(17 downto 0);

    process(clk)
    begin
        if rising_edge(clk) then
            -- Defaults
            ALU_Load  <= (others => '0');
            ALU_Sel   <= (others => '0');
            ALU_En    <= (others => '0');
            ALU_AMF   <= "10011";   -- ADD by default
            ALU_CI    <= '0';
            MAC_Load  <= (others => '0');
            MAC_Sel   <= (others => '0');
            MAC_En    <= (others => '0');
            MAC_AMF   <= (others => '0');
            SHF_Load  <= (others => '0');
            SHF_Sel   <= (others => '0');
            SHF_En    <= (others => '0');
            SHF_offset<= (others => '0');
            SHF_HI_LO <= '0';
            SHF_pass  <= '1';   -- pass mode
            SHF_x_in  <= '0';

            case instr_type is

                -- =============================================
                -- "0100": Load Immediate
                -- Put 16-bit immediate on DMD, load target reg
                -- DREG encoding follows ADSP-21XX standard
                -- =============================================
                when "0100" =>
                    DMD <= imm_data;
                    case dreg is
                        when "0000" => ALU_Load(0) <= '1';  -- AX0
                        when "0001" => ALU_Load(1) <= '1';  -- AX1
                        when "0010" => MAC_Load(0) <= '1';  -- MX0
                        when "0011" => MAC_Load(1) <= '1';  -- MX1
                        when "0100" => ALU_Load(2) <= '1';  -- AY0
                        when "0101" => ALU_Load(3) <= '1';  -- AY1
                        when "0110" => MAC_Load(2) <= '1';  -- MY0
                        when "0111" => MAC_Load(3) <= '1';  -- MY1
                        when "1110" => SHF_Load(0) <= '1';  -- SI
                        when others => null;
                    end case;

                -- =============================================
                -- "0010": ALU / MAC Compute
                -- PMD[17]='1' -> ALU,  PMD[17]='0' -> MAC
                -- =============================================
                when "0010" =>
                    if PMD(17) = '1' then
                        -- ALU operation (e.g. AR = AX0 + AY1)
                        ALU_AMF     <= "10011";     -- ADD
                        -- X source: AX0 (Sel1=0, Sel2=0)
                        ALU_Sel(0)  <= '0';
                        ALU_Sel(1)  <= '0';
                        -- Y source: AY1 (Sel3=1, Sel4=0)
                        ALU_Sel(2)  <= '1';
                        ALU_Sel(3)  <= '0';
                        -- Destination: AR, drive to R bus
                        ALU_Sel(4)  <= '0';
                        ALU_Load(4) <= '1';         -- load AR register
                        ALU_En(0)   <= '1';         -- AR -> R bus
                    else
                        -- MAC operation (e.g. MR0 = MX0 * MY1)
                        MAC_AMF     <= "00000";     -- multiply
                        MAC_Sel(0)  <= '0';         -- MX0
                        MAC_Sel(1)  <= '1';         -- MY1
                        MAC_Load(7) <= '1';         -- load MR
                        MAC_En(3)   <= '1';         -- MR0 -> R bus
                    end if;

                -- =============================================
                -- "0000": Shifter / Sequencer / Idle
                -- Detect shifter by non-zero upper bits
                -- =============================================
                when "0000" =>
                    if PMD(19 downto 16) /= "0000" then
                        -- Shifter operation (e.g. SR = Lshift(-5))
                        SHF_offset   <= PMD(19 downto 12);
                        SHF_HI_LO   <= '0';
                        SHF_pass    <= '0';
                        SHF_x_in    <= '0';
                        SHF_Sel(1 downto 0) <= "00";  -- SI as input
                        SHF_Sel(3 downto 2) <= "00";  -- SR0 as output
                        SHF_Load(1) <= '1';             -- load SR
                    end if;
                    -- else: Idle / sequencer - no action

                when others =>
                    null;

            end case;
        end if;
    end process;
end architecture behavioral;
