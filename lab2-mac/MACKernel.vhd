library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MACKernel is
    port(
        X, Y : in std_logic_vector(15 downto 0);
        MR_in : in std_logic_vector(31 downto 0);
        AMF : in std_logic_vector(4 downto 0);
        MR_out : out std_logic_vector(31 downto 0)
    );
end MACKernel;

architecture behav of MACKernel is
begin
    process(X, Y, MR_in, AMF)
        variable x_s, y_s : signed(15 downto 0);
        variable product : signed(31 downto 0);
        variable mr_s : signed(31 downto 0);
        variable result : signed(31 downto 0);
    begin
        x_s := signed(X);
        y_s := signed(Y);
        mr_s := signed(MR_in);
        

        product := x_s * y_s;
        
        case AMF is
            when "01100" =>

                result := product;
            when "01101" =>

                result := mr_s + product;
            when others =>
                result := product;
        end case;
        
        MR_out <= std_logic_vector(result);
    end process;
end behav;
