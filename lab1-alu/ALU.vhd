library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity ALU is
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
end ALU;

architecture struct of ALU is
    signal DMD_bus : std_logic_vector(15 downto 0);
    signal R_bus   : std_logic_vector(15 downto 0);
    signal AX0_o, AX1_o : std_logic_vector(15 downto 0);
    signal AY0_o, AY1_o : std_logic_vector(15 downto 0);
    signal AF_o         : std_logic_vector(15 downto 0);
    signal AR_o         : std_logic_vector(15 downto 0);
    signal S3, S4, S8, S10, S12, S13 : std_logic_vector(15 downto 0);
    signal Sel1_b, Sel2_b, Sel3_b, Sel4_b, Sel5_b : std_logic;
    signal Load_AR, Load_AF : std_logic;
    signal En_AR, En_AF : std_logic;
    signal AMF_int : std_logic_vector(4 downto 0);
    signal state : integer range 0 to 3 := 0;
    signal seven_seg : std_logic_vector(6 downto 0);

begin
    AX0_o <= x"000B"; -- 11
    AX1_o <= x"0005"; -- 5
    AY0_o <= x"0007"; -- 7
    AY1_o <= x"000D"; -- 13

    process(CLK)
    begin
        if rising_edge(CLK) then
            if state < 3 then
                state <= state + 1;
            end if;
        end if;
    end process;
    
    process(state)
    begin
        Sel1_b <= '0';
        Sel2_b <= '0';
        Sel3_b <= '0';
        Sel4_b <= '0';
        Sel5_b <= '0';
        Load_AR <= '0';
        Load_AF <= '0';
        En_AR <= '0';
        En_AF <= '0';
        AMF_int <= "10011";
        
        case state is
            when 0 =>
                null;
                
            when 1 =>
                Sel1_b <= '0';
                Sel2_b <= '0';
                Sel3_b <= '1';
                Sel4_b <= '0';
                Sel5_b <= '0';
                Load_AR <= '1';
                AMF_int <= "10011";
                
            when 2 =>
                En_AR <= '1';
                Sel2_b <= '1';
                Sel3_b <= '0';
                Sel4_b <= '0';
                Load_AF <= '1';
                AMF_int <= "10011";
                
            when 3 =>
                Sel1_b <= '1';
                Sel2_b <= '0';
                En_AF <= '1';
                Sel4_b <= '1';
                Sel5_b <= '0';
                Load_AR <= '1';
                AMF_int <= "10011";
                
            when others =>
                null;
        end case;
    end process;

    MUX1 : entity work.Multiplexer
        port map(AX0_o, AX1_o, Sel1_b, S3);

    MUX2 : entity work.Multiplexer
        port map(S3, R_bus, Sel2_b, S4);

    MUX3 : entity work.Multiplexer
        port map(AY0_o, AY1_o, Sel3_b, S8);

    MUX4 : entity work.Multiplexer
        port map(S8, R_bus, Sel4_b, S10);

    CORE : entity work.ALUKernel
        port map(
            X   => S4,
            Y   => S10,
            CI  => '0',
            AMF => AMF_int,
            R   => S12,
            AZ  => AZ,
            AN  => AN,
            AC  => AC,
            AV  => AV,
            AS  => AS
        );

    MUX5 : entity work.Multiplexer
        port map(S12, R_bus, Sel5_b, S13);

    AR : entity work.ALURegister
        port map(S13, Load_AR, CLK, AR_o);

    E3 : entity work.TriStateBuffer
        port map(AR_o, En_AR, R_bus);

    AF : entity work.ALURegister
        port map(S12, Load_AF, CLK, AF_o);

    E4 : entity work.TriStateBuffer
        port map(AF_o, En_AF, R_bus);

    R       <= R_bus;
    
    process(CLK)
    begin
        if rising_edge(CLK) then
            if Load_AR = '1' then
                alu_out <= S13;
            elsif Load_AF = '1' then
                alu_out <= S12; 
            end if;
        end if;
    end process;

    HEX_DISPLAY : entity work.Display
        port map(alu_out(3 downto 0), seven_seg);

    HEX0 <= seven_seg;

end struct;
