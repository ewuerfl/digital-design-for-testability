-- ============================================================
-- Processor
-- ECE 455 - Project 5: DSP Integration
--
-- Connects: ProgramSequencer + ALU (Lab1) + MAC + Shifter
-- ALU interface matches Lab 1 ALU.vhd exactly.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity processor is
    port (
        clk          : in    std_logic;
        reset        : in    std_logic;
        -- Buses
        PMA          : out   std_logic_vector(13 downto 0);
        PMD          : in    std_logic_vector(23 downto 0);
        DMD          : inout std_logic_vector(15 downto 0);
        R            : inout std_logic_vector(15 downto 0);
        -- ALU control (Lab 1 interface)
        ALU_Load     : in    std_logic_vector(5 downto 0);
        ALU_Sel      : in    std_logic_vector(4 downto 0);
        ALU_En       : in    std_logic_vector(3 downto 0);
        ALU_AMF      : in    std_logic_vector(4 downto 0);
        ALU_CI       : in    std_logic;
        -- MAC control
        MAC_Load     : in    std_logic_vector(7 downto 0);
        MAC_Sel      : in    std_logic_vector(10 downto 0);
        MAC_En       : in    std_logic_vector(5 downto 0);
        MAC_AMF      : in    std_logic_vector(4 downto 0);
        -- Shifter control
        SHF_Load     : in    std_logic_vector(2 downto 0);
        SHF_Sel      : in    std_logic_vector(3 downto 0);
        SHF_En       : in    std_logic_vector(3 downto 0);
        SHF_offset   : in    std_logic_vector(7 downto 0);
        SHF_HI_LO    : in    std_logic;
        SHF_pass     : in    std_logic;
        SHF_x_in     : in    std_logic;
        -- Sequencer inputs from controller
        SEQ_AddJump  : in    std_logic_vector(13 downto 0);
        SEQ_AddTC    : in    std_logic_vector(17 downto 0)
    );
end entity processor;

architecture structural of processor is

    -- ASTAT: packed from ALU flags for ProgramSequencer
    -- (0)=AZ, (1)=AN, (2)=AV, (3)=AC, (4)=AS, (5)=0, (6)=MV, (7)=0
    signal ASTAT    : std_logic_vector(7 downto 0);
    signal AZ_s, AN_s, AC_s, AV_s, AS_s : std_logic;
    signal MV_s     : std_logic;

    -- PMA from sequencer
    signal PMA_sig  : std_logic_vector(13 downto 0);

    -- R bus outputs from MAC and Shifter
    signal MAC_R_sig : std_logic_vector(15 downto 0);
    signal SHF_R_sig : std_logic_vector(15 downto 0);

    component ALU
        port(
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
    end component;

    component MAC
        port(
            clk      : in    std_logic;
            DMD      : inout std_logic_vector(15 downto 0);
            s_mac    : in    std_logic_vector(10 downto 0);
            s2_mac   : in    std_logic_vector(1 downto 0);
            load_mac : in    std_logic_vector(7 downto 0);
            bc_mac   : in    std_logic_vector(5 downto 0);
            control  : in    std_logic_vector(4 downto 0);
            R_bus    : out   std_logic_vector(15 downto 0);
            MV       : out   std_logic
        );
    end component;

    component Shifter
        port(
            clk          : in    std_logic;
            DMD          : inout std_logic_vector(15 downto 0);
            s_shifter    : in    std_logic_vector(3 downto 0);
            load_shifter : in    std_logic_vector(2 downto 0);
            bc_shifter   : in    std_logic_vector(3 downto 0);
            pass         : in    std_logic;
            x_in         : in    std_logic;
            HI_LO        : in    std_logic;
            offset       : in    std_logic_vector(7 downto 0);
            R_bus        : out   std_logic_vector(15 downto 0)
        );
    end component;

    component ProgramSequencer
        port(
            CLK       : in  std_logic;
            Reset     : in  std_logic;
            En        : in  std_logic;
            Inst      : in  std_logic_vector(23 downto 0);
            ASTAT     : in  std_logic_vector(7 downto 0);
            AddJump   : in  std_logic_vector(13 downto 0);
            AddTC     : in  std_logic_vector(17 downto 0);
            IRAddress : in  std_logic_vector(13 downto 0);
            PMA_out   : out std_logic_vector(13 downto 0)
        );
    end component;

begin
    -- Pack ASTAT from ALU flags
    ASTAT(0) <= AZ_s;
    ASTAT(1) <= AN_s;
    ASTAT(2) <= AV_s;
    ASTAT(3) <= AC_s;
    ASTAT(4) <= AS_s;
    ASTAT(5) <= '0';
    ASTAT(6) <= MV_s;
    ASTAT(7) <= '0';

    -- ALU (Lab 1 interface)
    ALU_INST: ALU port map(
        CLK  => clk,
        Load => ALU_Load,
        Sel  => ALU_Sel,
        En   => ALU_En,
        AMF  => ALU_AMF,
        CI   => ALU_CI,
        DMD  => DMD,
        R    => R,
        AZ   => AZ_s,
        AN   => AN_s,
        AC   => AC_s,
        AV   => AV_s,
        AS   => AS_s
    );

    -- MAC
    MAC_INST: MAC port map(
        clk      => clk,
        DMD      => DMD,
        s_mac    => MAC_Sel,
        s2_mac   => "00",
        load_mac => MAC_Load,
        bc_mac   => MAC_En,
        control  => MAC_AMF,
        R_bus    => MAC_R_sig,
        MV       => MV_s
    );

    -- Shifter
    SHF_INST: Shifter port map(
        clk          => clk,
        DMD          => DMD,
        s_shifter    => SHF_Sel,
        load_shifter => SHF_Load,
        bc_shifter   => SHF_En,
        pass         => SHF_pass,
        x_in         => SHF_x_in,
        HI_LO        => SHF_HI_LO,
        offset       => SHF_offset,
        R_bus        => SHF_R_sig
    );

    -- Program Sequencer (Lab 3 logic)
    SEQ_INST: ProgramSequencer port map(
        CLK       => clk,
        Reset     => reset,
        En        => '1',
        Inst      => PMD,
        ASTAT     => ASTAT,
        AddJump   => SEQ_AddJump,
        AddTC     => SEQ_AddTC,
        IRAddress => (others => '0'),
        PMA_out   => PMA_sig
    );

    PMA <= PMA_sig;

    -- Drive R bus: MAC result or Shifter result when active,
    -- otherwise ALU drives R (already connected via ALU.vhd)
    R <= MAC_R_sig when MAC_En(3) = '1' else
         SHF_R_sig when SHF_Load(1) = '1' else
         (others => 'Z');

end architecture structural;
