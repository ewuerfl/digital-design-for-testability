library ieee;
use ieee.std_logic_1164.all;

entity ALU_top_board is
    port(
        CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(0 downto 0);  -- KEY(0) is the button
        HEX0     : out std_logic_vector(6 downto 0)
    );
end ALU_top_board;

architecture rtl of ALU_top_board is
    -- Debouncer signals
    signal key_sync0, key_sync1, key_sync2 : std_logic := '1';
    signal key_debounced : std_logic := '1';
    signal key_prev : std_logic := '1';
    signal button_pulse : std_logic := '0';
    
    -- Slow clock for ALU (derived from button press)
    signal alu_clk : std_logic := '0';
    signal pulse_stretch_count : integer range 0 to 10 := 0;
    
    -- ALU signals (all unused inputs tied off)
    signal Load   : std_logic_vector(5 downto 0) := (others => '0');
    signal Sel    : std_logic_vector(7 downto 0) := (others => '0');
    signal DMD    : std_logic_vector(15 downto 0) := (others => 'Z');
    signal R      : std_logic_vector(15 downto 0);
    signal PMD    : std_logic_vector(23 downto 0) := (others => '0');
    signal AMF    : std_logic_vector(4 downto 0) := (others => '0');
    signal CI     : std_logic := '0';
    signal En     : std_logic_vector(3 downto 0) := (others => '0');
    signal AZ, AN, AC, AV, AS : std_logic;
    signal alu_out : std_logic_vector(15 downto 0);
    
begin
    --------------------------------------------------
    -- BUTTON DEBOUNCER & EDGE DETECTOR
    --------------------------------------------------
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            -- Synchronize button input (3-stage for metastability)
            key_sync0 <= KEY(0);
            key_sync1 <= key_sync0;
            key_sync2 <= key_sync1;
            
            -- Simple debounce: use the stable synchronized value
            key_debounced <= key_sync2;
            
            -- Edge detector: detect button press (falling edge on DE2, active low)
            key_prev <= key_debounced;
            if key_debounced = '0' and key_prev = '1' then
                button_pulse <= '1';
                pulse_stretch_count <= 10;  -- Stretch pulse for 10 clock cycles
            elsif pulse_stretch_count > 0 then
                pulse_stretch_count <= pulse_stretch_count - 1;
                button_pulse <= '1';
            else
                button_pulse <= '0';
            end if;
        end if;
    end process;
    
    --------------------------------------------------
    -- GENERATE ALU CLOCK FROM BUTTON PRESS
    --------------------------------------------------
    -- Create a proper clock edge that the ALU can see
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            if button_pulse = '1' and alu_clk = '0' then
                -- Start of button press: generate rising edge
                alu_clk <= '1';
            elsif button_pulse = '0' and alu_clk = '1' then
                -- End of button press: generate falling edge
                alu_clk <= '0';
            end if;
        end if;
    end process;
    
    --------------------------------------------------
    -- ALU INSTANCE
    --------------------------------------------------
    U_ALU : entity work.ALU
        port map(
            CLK     => alu_clk,     -- Proper clock from button
            Load    => Load,
            Sel     => Sel,
            DMD     => DMD,
            R       => R,
            PMD     => PMD,
            AMF     => AMF,
            CI      => CI,
            En      => En,
            AZ      => AZ,
            AN      => AN,
            AC      => AC,
            AV      => AV,
            AS      => AS,
            alu_out => alu_out,
            HEX0    => HEX0
        );

end rtl;
