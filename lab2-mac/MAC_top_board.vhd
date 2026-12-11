library ieee;
use ieee.std_logic_1164.all;

entity MAC_top_board is
    port(
        CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(0 downto 0);
        HEX0     : out std_logic_vector(6 downto 0)
    );
end MAC_top_board;

architecture rtl of MAC_top_board is
    signal key_sync0, key_sync1, key_sync2 : std_logic := '1';
    signal key_debounced : std_logic := '1';
    signal key_prev : std_logic := '1';
    signal button_pulse : std_logic := '0';
    signal mac_clk : std_logic := '0';
    signal pulse_stretch_count : integer range 0 to 10 := 0;
    signal Load   : std_logic_vector(5 downto 0) := (others => '0');
    signal Sel    : std_logic_vector(7 downto 0) := (others => '0');
    signal AMF    : std_logic_vector(4 downto 0) := (others => '0');
    signal CI     : std_logic := '0';
    signal En     : std_logic_vector(3 downto 0) := (others => '0');
    signal mac_out : std_logic_vector(31 downto 0);
begin
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            key_sync0 <= KEY(0);
            key_sync1 <= key_sync0;
            key_sync2 <= key_sync1;
            key_debounced <= key_sync2;
            key_prev <= key_debounced;
            
            if key_debounced = '0' and key_prev = '1' then
                button_pulse <= '1';
                pulse_stretch_count <= 10;
            elsif pulse_stretch_count > 0 then
                pulse_stretch_count <= pulse_stretch_count - 1;
                button_pulse <= '1';
            else
                button_pulse <= '0';
            end if;
        end if;
    end process;
    
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            if button_pulse = '1' and mac_clk = '0' then
                mac_clk <= '1';
            elsif button_pulse = '0' and mac_clk = '1' then
                mac_clk <= '0';
            end if;
        end if;
    end process;
    
    U_MAC : entity work.MAC
        port map(
            CLK     => mac_clk,
            Load    => Load,
            Sel     => Sel,
            AMF     => AMF,
            CI      => CI,
            En      => En,
            mac_out => mac_out,
            HEX0    => HEX0
        );
end rtl;
