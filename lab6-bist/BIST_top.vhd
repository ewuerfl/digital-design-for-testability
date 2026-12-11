

library ieee;
use ieee.std_logic_1164.all;

entity BIST_top is
    port(
        Clk   : in  std_logic;
        Reset : in  std_logic;
        Stop  : in  std_logic;
        Match : out std_logic   
                                
    );
end BIST_top;

architecture struct of BIST_top is


    constant EXPECTED_SIG : std_logic_vector(20 downto 0) := "001011010001001111111";

    signal lfsr_data  : std_logic_vector(37 downto 0);


    signal X_in   : std_logic_vector(15 downto 0);
    signal Y_in   : std_logic_vector(15 downto 0);
    signal CI_in  : std_logic;
    signal AMF_in : std_logic_vector(4 downto 0);


    signal R_out  : std_logic_vector(15 downto 0);
    signal AZ_out : std_logic;
    signal AN_out : std_logic;
    signal AC_out : std_logic;
    signal AV_out : std_logic;
    signal AS_out : std_logic;


    signal misr_in  : std_logic_vector(20 downto 0);
    signal misr_out : std_logic_vector(20 downto 0);

begin


    X_in   <= lfsr_data(37 downto 22);
    Y_in   <= lfsr_data(21 downto 6);
    CI_in  <= lfsr_data(5);
    AMF_in <= lfsr_data(4 downto 0);


    misr_in <= R_out & AZ_out & AN_out & AC_out & AV_out & AS_out;


    Match <= '1' when misr_out = EXPECTED_SIG else '0';



    PRPG : entity work.LFSR
        port map(
            Clk   => Clk,
            Reset => Reset,
            Stop  => Stop,
            Data  => lfsr_data
        );

    CUT : entity work.ALUKernel
        port map(
            X   => X_in,
            Y   => Y_in,
            CI  => CI_in,
            AMF => AMF_in,
            R   => R_out,
            AZ  => AZ_out,
            AN  => AN_out,
            AC  => AC_out,
            AV  => AV_out,
            AS  => AS_out
        );

    SIG : entity work.MISR
        port map(
            Clk      => Clk,
            Reset    => Reset,
            Data_in  => misr_in,
            Data_out => misr_out
        );

end struct;
