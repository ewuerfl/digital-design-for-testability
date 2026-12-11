-- ============================================================
-- TB_TOP_LEVEL.vhd
-- ECE 455 - Project 4: Data Address Generator
--
-- Testbench for TOP_LEVEL entity.
--
-- Simulation sequence mirrors slide 18 exactly:
--
--   PHASE 1 ? Load all registers onto DMD bus one clock at a time:
--     Load I0=0x0000, I1=0x0008, I2=0x0016, I3=0x0024
--     Load M0=0x0002, M1=0x0000, M2=0x0004, M3=0x0006
--     Load L0=0x0000, L1=0x0000, L2=0x0000, L3=0x0000
--
--   PHASE 2 ? Execute 4 memory read operations:
--     DM(I0,M1) -> address should be 0x0000
--     DM(I1,M0) -> address should be 0x000A
--     DM(I2,M3) -> address should be 0x001C
--     DM(I3,M2) -> address should be 0x0028
--
-- All L registers = 0x0000 -> linear addressing (no wrap)
-- bit_rvs = '0'            -> no bit reversal
-- wren    = '0'            -> read only
-- bc      = "000"          -> tri-state buffers disabled
--
-- Expected waveform checkpoints are marked with assertions.
-- ============================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity TB_TOP_LEVEL is
    -- Testbench has no ports
end entity TB_TOP_LEVEL;

architecture sim of TB_TOP_LEVEL is

    -- -------------------------------------------------------
    -- Component Under Test
    -- -------------------------------------------------------
    component TOP_LEVEL
        port (
            DMD     : inout std_logic_vector(15 downto 0);
            DMA     : inout std_logic_vector(13 downto 0);
            Data    : in    std_logic_vector(15 downto 0);
            wren    : in    std_logic;
            CLK     : in    std_logic;
            bit_rvs : in    std_logic;
            SEL     : in    std_logic_vector(6 downto 0);
            LOAD    : in    std_logic_vector(11 downto 0);
            bc      : in    std_logic_vector(2 downto 0);
            address : out   std_logic_vector(13 downto 0)
        );
    end component;

    -- -------------------------------------------------------
    -- Testbench signals (driven into UUT)
    -- -------------------------------------------------------
    signal tb_DMD     : std_logic_vector(15 downto 0) := (others => 'Z');
    signal tb_DMA     : std_logic_vector(13 downto 0);
    signal tb_Data    : std_logic_vector(15 downto 0) := (others => '0');
    signal tb_wren    : std_logic := '0';
    signal tb_CLK     : std_logic := '0';
    signal tb_bit_rvs : std_logic := '0';
    signal tb_SEL     : std_logic_vector(6 downto 0)  := (others => '0');
    signal tb_LOAD    : std_logic_vector(11 downto 0) := (others => '0');
    signal tb_bc      : std_logic_vector(2 downto 0)  := "000";
    signal tb_address : std_logic_vector(13 downto 0);

    -- -------------------------------------------------------
    -- Clock period constant
    -- -------------------------------------------------------
    constant CLK_PERIOD : time := 20 ns;   -- 50 MHz

    -- -------------------------------------------------------
    -- Helper procedure: drive a 14-bit value onto DMD[13:0]
    -- and pulse LOAD for one clock cycle to load a register.
    --
    --   reg_value : the 14-bit value to load
    --   load_bit  : which LOAD bit to assert (0-11)
    -- -------------------------------------------------------
    procedure load_register (
        signal   clk_sig  : in    std_logic;
        signal   dmd_sig  : out   std_logic_vector(15 downto 0);
        signal   load_sig : out   std_logic_vector(11 downto 0);
        constant reg_val  : in    std_logic_vector(13 downto 0);
        constant load_bit : in    integer
    ) is
        variable load_vec : std_logic_vector(11 downto 0);
    begin
        -- Build the load vector with exactly one bit set
        load_vec := (others => '0');
        load_vec(load_bit) := '1';

        -- Place value on DMD bus (upper 2 bits padded to 0)
        dmd_sig  <= "00" & reg_val;

        -- Assert the correct LOAD bit as a complete vector
        -- (avoids delta-cycle conflict from two separate assignments)
        load_sig <= load_vec;

        -- Wait for one rising edge to latch into the register
        wait until rising_edge(clk_sig);
        wait for CLK_PERIOD / 4;

        -- De-assert LOAD and release DMD bus
        load_sig <= (others => '0');
        dmd_sig  <= (others => 'Z');
    end procedure;

begin

    -- -------------------------------------------------------
    -- Clock generator: 50 MHz, 50% duty cycle
    -- -------------------------------------------------------
    CLK_GEN : process
    begin
        tb_CLK <= '0';
        wait for CLK_PERIOD / 2;
        tb_CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- -------------------------------------------------------
    -- Unit Under Test
    -- -------------------------------------------------------
    UUT : TOP_LEVEL
        port map (
            DMD     => tb_DMD,
            DMA     => tb_DMA,
            Data    => tb_Data,
            wren    => tb_wren,
            CLK     => tb_CLK,
            bit_rvs => tb_bit_rvs,
            SEL     => tb_SEL,
            LOAD    => tb_LOAD,
            bc      => tb_bc,
            address => tb_address
        );

    -- -------------------------------------------------------
    -- Stimulus process
    -- -------------------------------------------------------
    STIMULUS : process
    begin

        -- ===================================================
        -- INITIAL STATE
        -- ===================================================
        tb_wren    <= '0';      -- read mode throughout
        tb_bit_rvs <= '0';      -- no bit reversal
        tb_bc      <= "000";    -- tri-state buffers off
        tb_SEL     <= "0000000";
        tb_LOAD    <= (others => '0');
        tb_DMD     <= (others => 'Z');

        -- Wait for 2 clock cycles before starting
        wait for CLK_PERIOD * 2;

        -- ===================================================
        -- PHASE 1: Load all I, M, L registers
        -- LOAD bit mapping:
        --   LOAD(0-3)  = L0-L3
        --   LOAD(4-7)  = I0-I3
        --   LOAD(8-11) = M0-M3
        -- ===================================================
        report "=== PHASE 1: Loading registers ===";

        -- Load I0 = 0x0000  (LOAD bit 4)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 4);
        report "DIAG: After I0 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load I1 = 0x0008  (LOAD bit 5)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0008#, 14)), 5);
        report "DIAG: After I1 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load I2 = 0x0016  (LOAD bit 6)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0016#, 14)), 6);
        report "DIAG: After I2 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load I3 = 0x0024  (LOAD bit 7)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0024#, 14)), 7);
        report "DIAG: After I3 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load M0 = 0x0002  (LOAD bit 8)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0002#, 14)), 8);
        report "DIAG: After M0 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load M1 = 0x0000  (LOAD bit 9)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 9);
        report "DIAG: After M1 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load M2 = 0x0004  (LOAD bit 10)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0004#, 14)), 10);
        report "DIAG: After M2 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load M3 = 0x0006  (LOAD bit 11)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0006#, 14)), 11);
        report "DIAG: After M3 load - DMD=" & integer'image(to_integer(unsigned(tb_DMD)))
               & " LOAD=" & integer'image(to_integer(unsigned(tb_LOAD)))
               & " address=" & integer'image(to_integer(unsigned(tb_address)));
        wait for CLK_PERIOD;

        -- Load L0 = 0x0000  (LOAD bit 0)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 0);
        wait for CLK_PERIOD;

        -- Load L1 = 0x0000  (LOAD bit 1)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 1);
        wait for CLK_PERIOD;

        -- Load L2 = 0x0000  (LOAD bit 2)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 2);
        wait for CLK_PERIOD;

        -- Load L3 = 0x0000  (LOAD bit 3)
        load_register(tb_CLK, tb_DMD, tb_LOAD,
                      std_logic_vector(to_unsigned(16#0000#, 14)), 3);
        wait for CLK_PERIOD * 2;

        -- Diagnostic: dump SEL test before phase 2
        -- Set SEL to select I1 and M0, check address immediately
        report "DIAG: Pre-phase2 check - setting SEL for I1+M0";
        tb_SEL <= "0001000";
        wait for CLK_PERIOD;
        report "DIAG: SEL=0001000 address=" & integer'image(to_integer(unsigned(tb_address)))
               & " (expect 10 if I1=8 and M0=2 loaded correctly)";

        -- ===================================================
        -- PHASE 2: Execute 4 memory read operations
        --
        -- SEL bit mapping:
        --   SEL(1:0) = MUX0 -> which L feeds Modulus Logic
        --   SEL(2)   = MUX1 -> I or M to DMD read-back
        --   SEL(4:3) = MUX2 -> which I feeds ADD
        --   SEL(6:5) = MUX3 -> which M feeds ADD
        -- ===================================================
        report "=== PHASE 2: Memory read operations ===";

        -- ---------------------------------------------------
        -- Operation 1: DM(I0, M1)
        --   MUX2 select I0 -> SEL(4:3) = "00"
        --   MUX3 select M1 -> SEL(6:5) = "01"
        --   MUX0 select L0 -> SEL(1:0) = "00"
        --   Expected address = I0 + M1 = 0x0000 + 0x0000 = 0x0000
        -- ---------------------------------------------------
        tb_SEL <= "0100000";   -- SEL(6:5)="01", SEL(4:3)="00", SEL(2)='0', SEL(1:0)="00"
        wait for CLK_PERIOD * 2;

        -- Check address output
        assert tb_address = std_logic_vector(to_unsigned(16#0000#, 14))
            report "FAIL: DM(I0,M1) address expected 0x0000, got 0x" &
                   integer'image(to_integer(unsigned(tb_address)))
            severity error;
        report "DM(I0,M1) -> address = 0x" &
               integer'image(to_integer(unsigned(tb_address)));

        wait for CLK_PERIOD * 2;

        -- ---------------------------------------------------
        -- Operation 2: DM(I1, M0)
        --   MUX2 select I1 -> SEL(4:3) = "01"
        --   MUX3 select M0 -> SEL(6:5) = "00"
        --   Expected address = I1 + M0 = 0x0008 + 0x0002 = 0x000A
        -- ---------------------------------------------------
        tb_SEL <= "0001000";   -- SEL(6:5)="00", SEL(4:3)="01", SEL(2)='0', SEL(1:0)="00"
        wait for CLK_PERIOD * 2;

        assert tb_address = std_logic_vector(to_unsigned(16#000A#, 14))
            report "FAIL: DM(I1,M0) address expected 0x000A, got 0x" &
                   integer'image(to_integer(unsigned(tb_address)))
            severity error;
        report "DM(I1,M0) -> address = 0x" &
               integer'image(to_integer(unsigned(tb_address)));

        wait for CLK_PERIOD * 2;

        -- ---------------------------------------------------
        -- Operation 3: DM(I2, M3)
        --   MUX2 select I2 -> SEL(4:3) = "10"
        --   MUX3 select M3 -> SEL(6:5) = "11"
        --   Expected address = I2 + M3 = 0x0016 + 0x0006 = 0x001C
        -- ---------------------------------------------------
        tb_SEL <= "1110000";   -- SEL(6:5)="11", SEL(4:3)="10", SEL(2)='0', SEL(1:0)="00"
        wait for CLK_PERIOD * 2;

        assert tb_address = std_logic_vector(to_unsigned(16#001C#, 14))
            report "FAIL: DM(I2,M3) address expected 0x001C, got 0x" &
                   integer'image(to_integer(unsigned(tb_address)))
            severity error;
        report "DM(I2,M3) -> address = 0x" &
               integer'image(to_integer(unsigned(tb_address)));

        wait for CLK_PERIOD * 2;

        -- ---------------------------------------------------
        -- Operation 4: DM(I3, M2)
        --   MUX2 select I3 -> SEL(4:3) = "11"
        --   MUX3 select M2 -> SEL(6:5) = "10"
        --   Expected address = I3 + M2 = 0x0024 + 0x0004 = 0x0028
        -- ---------------------------------------------------
        tb_SEL <= "1011000";   -- SEL(6:5)="10", SEL(4:3)="11", SEL(2)='0', SEL(1:0)="00"
        wait for CLK_PERIOD * 2;

        assert tb_address = std_logic_vector(to_unsigned(16#0028#, 14))
            report "FAIL: DM(I3,M2) address expected 0x0028, got 0x" &
                   integer'image(to_integer(unsigned(tb_address)))
            severity error;
        report "DM(I3,M2) -> address = 0x" &
               integer'image(to_integer(unsigned(tb_address)));

        wait for CLK_PERIOD * 2;

        -- ===================================================
        -- SIMULATION COMPLETE
        -- ===================================================
        report "=== SIMULATION COMPLETE ===" severity note;
        wait;   -- stop simulation

    end process;

end architecture sim;