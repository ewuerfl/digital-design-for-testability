-- ============================================================
-- Final DSP Top Level
-- ECE 455 - Project 5: DSP Integration
--
-- Connects: Program Memory → Controller → Processor
-- ALU uses Lab 1 components and interface.
-- Program Sequencer uses Lab 3 logic.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity final_dsp is
    port (
        clk : in    std_logic;
        rs  : in    std_logic;
        R   : inout std_logic_vector(15 downto 0)
    );
end entity final_dsp;

architecture structural of final_dsp is

    signal PMA_bus  : std_logic_vector(13 downto 0);
    signal PMD_bus  : std_logic_vector(23 downto 0);
    signal DMD_bus  : std_logic_vector(15 downto 0);

    -- Controller → Processor signals
    signal ALU_Load     : std_logic_vector(5 downto 0);
    signal ALU_Sel      : std_logic_vector(4 downto 0);
    signal ALU_En       : std_logic_vector(3 downto 0);
    signal ALU_AMF      : std_logic_vector(4 downto 0);
    signal ALU_CI       : std_logic;
    signal MAC_Load     : std_logic_vector(7 downto 0);
    signal MAC_Sel      : std_logic_vector(10 downto 0);
    signal MAC_En       : std_logic_vector(5 downto 0);
    signal MAC_AMF      : std_logic_vector(4 downto 0);
    signal SHF_Load     : std_logic_vector(2 downto 0);
    signal SHF_Sel      : std_logic_vector(3 downto 0);
    signal SHF_En       : std_logic_vector(3 downto 0);
    signal SHF_offset   : std_logic_vector(7 downto 0);
    signal SHF_HI_LO    : std_logic;
    signal SHF_pass     : std_logic;
    signal SHF_x_in     : std_logic;
    signal SEQ_AddJump  : std_logic_vector(13 downto 0);
    signal SEQ_AddTC    : std_logic_vector(17 downto 0);

    component program_memory
        port(clk : in  std_logic;
             PMA : in  std_logic_vector(13 downto 0);
             PMD : out std_logic_vector(23 downto 0));
    end component;

    component controller
        port(clk        : in    std_logic;
             PMD        : in    std_logic_vector(23 downto 0);
             DMD        : inout std_logic_vector(15 downto 0);
             ALU_Load   : out   std_logic_vector(5 downto 0);
             ALU_Sel    : out   std_logic_vector(4 downto 0);
             ALU_En     : out   std_logic_vector(3 downto 0);
             ALU_AMF    : out   std_logic_vector(4 downto 0);
             ALU_CI     : out   std_logic;
             MAC_Load   : out   std_logic_vector(7 downto 0);
             MAC_Sel    : out   std_logic_vector(10 downto 0);
             MAC_En     : out   std_logic_vector(5 downto 0);
             MAC_AMF    : out   std_logic_vector(4 downto 0);
             SHF_Load   : out   std_logic_vector(2 downto 0);
             SHF_Sel    : out   std_logic_vector(3 downto 0);
             SHF_En     : out   std_logic_vector(3 downto 0);
             SHF_offset : out   std_logic_vector(7 downto 0);
             SHF_HI_LO  : out   std_logic;
             SHF_pass   : out   std_logic;
             SHF_x_in   : out   std_logic;
             SEQ_AddJump: out   std_logic_vector(13 downto 0);
             SEQ_AddTC  : out   std_logic_vector(17 downto 0));
    end component;

    component processor
        port(clk        : in    std_logic;
             reset      : in    std_logic;
             PMA        : out   std_logic_vector(13 downto 0);
             PMD        : in    std_logic_vector(23 downto 0);
             DMD        : inout std_logic_vector(15 downto 0);
             R          : inout std_logic_vector(15 downto 0);
             ALU_Load   : in    std_logic_vector(5 downto 0);
             ALU_Sel    : in    std_logic_vector(4 downto 0);
             ALU_En     : in    std_logic_vector(3 downto 0);
             ALU_AMF    : in    std_logic_vector(4 downto 0);
             ALU_CI     : in    std_logic;
             MAC_Load   : in    std_logic_vector(7 downto 0);
             MAC_Sel    : in    std_logic_vector(10 downto 0);
             MAC_En     : in    std_logic_vector(5 downto 0);
             MAC_AMF    : in    std_logic_vector(4 downto 0);
             SHF_Load   : in    std_logic_vector(2 downto 0);
             SHF_Sel    : in    std_logic_vector(3 downto 0);
             SHF_En     : in    std_logic_vector(3 downto 0);
             SHF_offset : in    std_logic_vector(7 downto 0);
             SHF_HI_LO  : in    std_logic;
             SHF_pass   : in    std_logic;
             SHF_x_in   : in    std_logic;
             SEQ_AddJump: in    std_logic_vector(13 downto 0);
             SEQ_AddTC  : in    std_logic_vector(17 downto 0));
    end component;

begin
    PM: program_memory port map(
        clk => clk, PMA => PMA_bus, PMD => PMD_bus);

    CTRL: controller port map(
        clk => clk, PMD => PMD_bus, DMD => DMD_bus,
        ALU_Load => ALU_Load, ALU_Sel => ALU_Sel,
        ALU_En   => ALU_En,   ALU_AMF => ALU_AMF, ALU_CI => ALU_CI,
        MAC_Load => MAC_Load, MAC_Sel => MAC_Sel,
        MAC_En   => MAC_En,   MAC_AMF => MAC_AMF,
        SHF_Load => SHF_Load, SHF_Sel => SHF_Sel,
        SHF_En   => SHF_En,   SHF_offset => SHF_offset,
        SHF_HI_LO => SHF_HI_LO, SHF_pass => SHF_pass,
        SHF_x_in => SHF_x_in,
        SEQ_AddJump => SEQ_AddJump, SEQ_AddTC => SEQ_AddTC);

    PROC: processor port map(
        clk => clk, reset => rs,
        PMA => PMA_bus, PMD => PMD_bus,
        DMD => DMD_bus, R   => R,
        ALU_Load => ALU_Load, ALU_Sel => ALU_Sel,
        ALU_En   => ALU_En,   ALU_AMF => ALU_AMF, ALU_CI => ALU_CI,
        MAC_Load => MAC_Load, MAC_Sel => MAC_Sel,
        MAC_En   => MAC_En,   MAC_AMF => MAC_AMF,
        SHF_Load => SHF_Load, SHF_Sel => SHF_Sel,
        SHF_En   => SHF_En,   SHF_offset => SHF_offset,
        SHF_HI_LO => SHF_HI_LO, SHF_pass => SHF_pass,
        SHF_x_in => SHF_x_in,
        SEQ_AddJump => SEQ_AddJump, SEQ_AddTC => SEQ_AddTC);

end architecture structural;
