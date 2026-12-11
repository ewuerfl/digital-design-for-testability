library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
 
entity DAG1 is
    port (
        DMD     : inout std_logic_vector(15 downto 0);  -- DMD Bus (16-bit)
        CLK     : in    std_logic;                        -- clock signal
        bit_rvs : in    std_logic;                        -- enable bit reverse
        SEL     : in    std_logic_vector(6 downto 0);    -- mux select lines
        LOAD    : in    std_logic_vector(11 downto 0);   -- register load enables
        bc      : in    std_logic_vector(2 downto 0);    -- tri-state buffer enables
        address : out   std_logic_vector(13 downto 0)    -- generated address output
    );
end entity DAG1;
 
architecture structural of DAG1 is

    component REG14
        port (
            input  : in  std_logic_vector(13 downto 0);
            CLK    : in  std_logic;
            Load   : in  std_logic;
 	    reset  : in  std_logic;
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component MUX4to1
        port (
            input1 : in  std_logic_vector(13 downto 0);
            input2 : in  std_logic_vector(13 downto 0);
            input3 : in  std_logic_vector(13 downto 0);
            input4 : in  std_logic_vector(13 downto 0);
            en     : in  std_logic_vector(1 downto 0);
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component MUX2to1
        port (
            input1 : in  std_logic_vector(13 downto 0);
            input2 : in  std_logic_vector(13 downto 0);
            en     : in  std_logic;
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component TRIBUF14
        port (
            input  : in  std_logic_vector(13 downto 0);
            en     : in  std_logic;
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component ADD
        port (
            I_reg  : in  std_logic_vector(13 downto 0);
            M_reg  : in  std_logic_vector(13 downto 0);
            result : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component MODULUS_LOGIC
        port (
            input  : in  std_logic_vector(13 downto 0);
            L_reg  : in  std_logic_vector(13 downto 0);
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    component BIT_REVERSE
        port (
            input  : in  std_logic_vector(13 downto 0);
            en     : in  std_logic;
            output : out std_logic_vector(13 downto 0)
        );
    end component;
 
    signal dmd_in : std_logic_vector(13 downto 0);
 
    signal L0_out, L1_out, L2_out, L3_out : std_logic_vector(13 downto 0);
 
    signal I0_out, I1_out, I2_out, I3_out : std_logic_vector(13 downto 0);
 
    signal M0_out, M1_out, M2_out, M3_out : std_logic_vector(13 downto 0);
 
    signal mux0_out : std_logic_vector(13 downto 0);  -- L register selected for modulus
    signal mux1_out : std_logic_vector(13 downto 0);  -- I register selected for DMD read
    signal mux2_out : std_logic_vector(13 downto 0);  -- I register selected for ADD
    signal mux3_out : std_logic_vector(13 downto 0);  -- M register selected for ADD
 
    signal add_result : std_logic_vector(13 downto 0);

    signal mod_out : std_logic_vector(13 downto 0);
 

    signal tbuf_I_out : std_logic_vector(13 downto 0);
    signal tbuf_M_out : std_logic_vector(13 downto 0);
    signal tbuf_L_out : std_logic_vector(13 downto 0);
 
begin
 
    dmd_in <= DMD(13 downto 0);
 
    L0_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(0), reset => '0', output => L0_out);
    L1_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(1), reset => '0', output => L1_out);
    L2_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(2), reset => '0', output => L2_out);
    L3_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(3), reset => '0', output => L3_out);
 
    I0_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(4), reset => '0', output => I0_out);
    I1_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(5), reset => '0', output => I1_out);
    I2_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(6), reset => '0', output => I2_out);
    I3_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(7), reset => '0', output => I3_out);
 
    M0_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(8), reset => '0', output => M0_out);
    M1_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(9), reset => '0', output => M1_out);
    M2_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(10), reset => '0', output => M2_out);
    M3_REG : REG14 port map (input => dmd_in, CLK => CLK, Load => LOAD(11), reset => '0', output => M3_out);
 
    MUX0 : MUX4to1 port map (
        input1 => L0_out,
        input2 => L1_out,
        input3 => L2_out,
        input4 => L3_out,
        en     => SEL(1 downto 0),
        output => mux0_out
    );
 
    MUX1 : MUX2to1 port map (
        input1 => mux2_out,   -- currently selected I (same pair as ADD input)
        input2 => mux3_out,   -- currently selected M
        en     => SEL(2),
        output => mux1_out
    );
 
    MUX2 : MUX4to1 port map (
        input1 => I0_out,
        input2 => I1_out,
        input3 => I2_out,
        input4 => I3_out,
        en     => SEL(4 downto 3),
        output => mux2_out
    );
 
    MUX3 : MUX4to1 port map (
        input1 => M0_out,
        input2 => M1_out,
        input3 => M2_out,
        input4 => M3_out,
        en     => SEL(6 downto 5),
        output => mux3_out
    );
 
    ADD_BLOCK : ADD port map (
        I_reg  => mux2_out,
        M_reg  => mux3_out,
        result => add_result
    );
 
    MOD_BLOCK : MODULUS_LOGIC port map (
        input  => add_result,
        L_reg  => mux0_out,
        output => mod_out
    );

    BITR_BLOCK : BIT_REVERSE port map (
        input  => mod_out,
        en     => bit_rvs,
        output => address
    );
 
    TBUF_I : TRIBUF14 port map (
        input  => mux2_out,
        en     => bc(0),
        output => tbuf_I_out
    );
 
    TBUF_M : TRIBUF14 port map (
        input  => mux3_out,
        en     => bc(1),
        output => tbuf_M_out
    );
 
    TBUF_L : TRIBUF14 port map (
        input  => mux0_out,
        en     => bc(2),
        output => tbuf_L_out
    );
 
    DMD(13 downto 0) <= tbuf_I_out when bc(0) = '1' else
                         tbuf_M_out when bc(1) = '1' else
                         tbuf_L_out when bc(2) = '1' else
                         (others => 'Z');
 
    DMD(15 downto 14) <= (others => 'Z');
 
end architecture structural;
