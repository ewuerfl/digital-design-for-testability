library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALUKernel is
    port(
        X, Y : in std_logic_vector(15 downto 0);
        CI : in std_logic;
        AMF : in std_logic_vector(4 downto 0);
        R : out std_logic_vector(15 downto 0);
        AZ, AN, AC, AV, AS : out std_logic
    );
end ALUKernel;

architecture behav_kernel of ALUKernel is 
begin
    process(X, Y, CI, AMF)
        variable x_s, y_s   : signed(15 downto 0);
        variable result_ext : signed(16 downto 0);
    begin
        x_s := signed(X);
        y_s := signed(Y);
        result_ext := (others => '0');
        
        case AMF is
            when "10011" => result_ext := resize(x_s + y_s, 17);  -- X + Y (our operation)
            when "10111" => result_ext := resize(x_s - y_s, 17);  -- X - Y
            when others  => result_ext := resize(x_s + y_s, 17);  -- Default to ADD
        end case;
        
        -- Outputs
        R  <= std_logic_vector(result_ext(15 downto 0));
        AC <= result_ext(16);
        AN <= result_ext(15);
        AS <= X(15);
        
        if result_ext(15 downto 0) = 0 then
            AZ <= '1';
        else
            AZ <= '0';
        end if;
        
        if (x_s(15) = y_s(15)) and (result_ext(15) /= x_s(15)) then
            AV <= '1';
        else
            AV <= '0';
        end if;
    end process;
end behav_kernel;
