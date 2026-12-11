library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity MAC is
    port(
        CLK     : in    std_logic;
        Load    : in    std_logic_vector(5 downto 0);
        Sel     : in    std_logic_vector(7 downto 0);
        AMF     : in    std_logic_vector(4 downto 0);
        CI      : in    std_logic;
        En      : in    std_logic_vector(3 downto 0);
        mac_out : out   std_logic_vector(31 downto 0);
        HEX0    : out   std_logic_vector(6 downto 0)
    );
end MAC;

architecture struct of MAC is

    signal MX0_o, MX1_o : std_logic_vector(15 downto 0);
    signal MY0_o, MY1_o : std_logic_vector(15 downto 0);
    
    signal MR_o : std_logic_vector(31 downto 0);
    
    signal X_input, Y_input : std_logic_vector(15 downto 0);
    signal MR_result : std_logic_vector(31 downto 0);
    
    signal Load_MR : std_logic;
    signal AMF_int : std_logic_vector(4 downto 0);
    
    signal state : integer range 0 to 2 := 0;
    
    signal seven_seg : std_logic_vector(6 downto 0);

begin

    MX0_o <= x"0003"; -- 3
    MX1_o <= x"0004"; -- 4
    MY0_o <= x"0005"; -- 5
    MY1_o <= x"0006"; -- 6

    process(CLK)
    begin
        if rising_edge(CLK) then
            if state < 2 then
                state <= state + 1;
            end if;
        end if;
    end process;
    
    process(state)
    begin
        Load_MR <= '0';
        AMF_int <= "01100";
        X_input <= MX1_o;
        Y_input <= MY0_o;
        
        case state is
            when 0 =>
                Load_MR <= '0';
                
            when 1 =>
            
                X_input <= MX1_o;
                Y_input <= MY0_o;
                Load_MR <= '1';
                AMF_int <= "01100"; 
                
            when 2 =>
                X_input <= MX0_o;
                Y_input <= MY1_o;
                Load_MR <= '1';
                AMF_int <= "01101";
                
            when others =>
                null;
        end case;
    end process;

    CORE : entity work.MACKernel
        port map(
            X      => X_input,
            Y      => Y_input,
            MR_in  => MR_o,
            AMF    => AMF_int,
            MR_out => MR_result
        );


    MR : entity work.MACRegister
        port map(MR_result, Load_MR, CLK, MR_o);

    mac_out <= MR_o;


    HEX_DISPLAY : entity work.Display
        port map(MR_o(3 downto 0), seven_seg);

    HEX0 <= seven_seg;

end struct;
