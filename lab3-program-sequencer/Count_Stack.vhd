library ieee;
use ieee.std_logic_1164.all;

entity Count_Stack is
	port( clk: in std_logic; --CLK for stack
		data_in: in std_logic_vector(13 downto 0); --Data being pushed
		data_out: in std_logic_vector(13 downto 0); --Data being pushed
		push, pop: in std_logic;
	    reset: in std_logic;
	    overflow: out std_logic;
	    underflow: out std_logic
		);
end Count_Stack;


architecture behav of Count_Stack is
begin
	process(cond_code, loop_cond)
	variable c: std_logic;
		begin

	end process;
			
type Stack is array(0 to 3) of std_logic_vector(17 downto 0);
signal stack : Stack := (others => (others =>'0'));
	signal index : INTEGER range 0 to 3 := 0;
begin

	process(clk)
	begin
	if rising_edge(clk) then
		underflow <= '0';
		overflow <= '0';
		if(Pop = '1') then
			if(index = 0) then
				underflow <= '1';
			else
				data_out <= stack(index-1);
				index <= index - 1;
			end if;
		elsif(Push = '1') then
			if(index = 3) then
				overflow <= '1';
			else
				stack(index) <= data_in;
				index <= index + 1;
			end if;
		else
			index <= index;
		end if;
	end if;
		
	

end process;
end behav;
