-- ============================================================
-- MAC (Multiply-Accumulate) Unit
-- ECE 455 - Project 5: DSP Integration
--
-- Registers: MX0, MX1, MY0, MY1, MR0, MR1, MR2, MF
-- Multiplier: 16x16 -> 32-bit result
-- Accumulate: MR (32-bit) = MX * MY + MR
--
-- s_mac(10 downto 0):
--   s_mac(0)   = MX mux (0=MX0, 1=MX1)
--   s_mac(1)   = MY mux (0=MY0, 1=MY1)
--   s_mac(3:2) = MR output select (00=MR0, 01=MR1, 10=MF)
--   s_mac(5:4) = MAC function (00=X*Y, 01=X*Y+MR, 10=X*Y-MR)
--
-- load_mac(7 downto 0):
--   load_mac(0) = load MX0   load_mac(1) = load MX1
--   load_mac(2) = load MY0   load_mac(3) = load MY1
--   load_mac(4) = load MR0 (low 16)
--   load_mac(5) = load MR1 (high 16)
--   load_mac(6) = load MF
--   load_mac(7) = load MR from multiplier result
--
-- bc_mac(5 downto 0):
--   bc_mac(0)=MX0->DMD, (1)=MX1->DMD, (2)=MY0->DMD
--   bc_mac(3)=MR0->DMD, (4)=MR1->DMD, (5)=MF->DMD
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MAC is
    port(
        clk      : in  std_logic;
        DMD      : inout std_logic_vector(15 downto 0);
        s_mac    : in  std_logic_vector(10 downto 0);
        s2_mac   : in  std_logic_vector(1 downto 0);   -- 4into1 mux select
        load_mac : in  std_logic_vector(7 downto 0);
        bc_mac   : in  std_logic_vector(5 downto 0);
        control  : in  std_logic_vector(4 downto 0);   -- MAC function code
        R_bus    : out std_logic_vector(15 downto 0);
        MV       : out std_logic
    );
end entity MAC;

architecture behavioral of MAC is
    -- Registers
    signal MX0, MX1 : std_logic_vector(15 downto 0) := (others => '0');
    signal MY0, MY1 : std_logic_vector(15 downto 0) := (others => '0');
    signal MR       : std_logic_vector(31 downto 0) := (others => '0'); -- 32-bit accumulator
    signal MF       : std_logic_vector(15 downto 0) := (others => '0');

    -- Mux outputs
    signal MX_sel : std_logic_vector(15 downto 0);
    signal MY_sel : std_logic_vector(15 downto 0);

    -- Multiplier result
    signal mult_result : std_logic_vector(31 downto 0);
    signal mac_result  : std_logic_vector(31 downto 0);

begin
    -- Input muxes
    MX_sel <= MX0 when s_mac(0) = '0' else MX1;
    MY_sel <= MY0 when s_mac(1) = '0' else MY1;

    -- Multiplier: signed 16x16 -> 32
    mult_result <= std_logic_vector(signed(MX_sel) * signed(MY_sel));

    -- MAC operation select
    mac_result <= mult_result                              when control(1 downto 0) = "00" else
                  std_logic_vector(signed(mult_result) + signed(MR)) when control(1 downto 0) = "01" else
                  std_logic_vector(signed(mult_result) - signed(MR)) when control(1 downto 0) = "10" else
                  mult_result;

    process(clk)
    begin
        if rising_edge(clk) then
            -- Load input registers from DMD
            if load_mac(0) = '1' then MX0 <= DMD; end if;
            if load_mac(1) = '1' then MX1 <= DMD; end if;
            if load_mac(2) = '1' then MY0 <= DMD; end if;
            if load_mac(3) = '1' then MY1 <= DMD; end if;
            -- Load MR from MAC result
            if load_mac(7) = '1' then MR <= mac_result; end if;
            -- Load MF from MR0
            if load_mac(6) = '1' then MF <= MR(15 downto 0); end if;
        end if;
    end process;

    -- R bus output: use combinational mac_result (not registered MR)
    -- so result appears in the SAME cycle as the MAC instruction, not one cycle late
    R_bus <= mac_result(15 downto 0)  when s_mac(3 downto 2) = "00" else
             mac_result(31 downto 16) when s_mac(3 downto 2) = "01" else
             MF                       when s_mac(3 downto 2) = "10" else
             mac_result(15 downto 0);

    -- MV overflow: when result exceeds 32-bit signed range
    MV <= '1' when (mac_result(31) /= mac_result(30)) else '0';

    -- DMD bus output via tri-state
    DMD <= MX0             when bc_mac(0) = '1' else
           MX1             when bc_mac(1) = '1' else
           MY0             when bc_mac(2) = '1' else
           MR(15 downto 0) when bc_mac(3) = '1' else
           MR(31 downto 16)when bc_mac(4) = '1' else
           MF              when bc_mac(5) = '1' else
           (others => 'Z');

end architecture behavioral;
