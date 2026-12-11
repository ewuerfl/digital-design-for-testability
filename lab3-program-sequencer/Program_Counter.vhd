library ieee;
use ieee.std_logic_1164.all;

Component Program_Counter is
	port( clk, rs : IN std_logic;
	      input : IN std_logic_vector(13 downto 0);
	      output : OUT std_logic vector(13 downto 0)
	);
end Component Program_Counter;

architecture behav of Program_Counter is
begin
	process(clk)
	variable pc : std_logic_vector(13 downto 0);
	begin
		
		if(clk = '1') then
			if(rs = '1') then
				pc := (other => "0");
			else
				pc := input;
		end if;
			output <= pc;
end process;
end behav;

Component increment is
	port(
		clk, reset, En : IN std_logic;
		incr_out: OUT std_logic_vector(13 downto 0);

	);

end Component increment;

architecture behav of increment is

signal pc1 : std_logic_vector(13 downto 0) := (others => '0');
begin
	process(clk)
	
	begin
		if(En = '1') then
			if(clk = '1') then
				if(rs = '1') then
					pc1 <= "00000000000001";
				else
					pc1 <= pc + 1;
				incr_out <= pc1;
			end if;
		end if;
end process;
end behav;

Component PC_Stack is
	port(
		clk, Pop, Push: IN std_logic;
		data_in: IN std_logic_vector (13 downto 0);
		
		data_out: OUT std_logic_vector (13 downto 0);
		
		overflow, underflow: OUT std_logic --overflow = 1 when stack is full, underflow = 1 when stack is empty
		);
end Component PC_Stack;



architecture behav of PC_Stack is
type Stack is array(0 to 15) of std_logic_vector(13 downto 0);
signal pcs : Stack := (others => (others =>'0'));
	signal index : INTEGER range 0 to 15 := 0;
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
				data_out <= pcs(index-1);
				index <= index - 1;
			end if;
		elsif(Push = '1') then
			if(index = 15) then
				overflow <= '1';
			else
				pcs(index) <= data_in;
				index <= index + 1;
			end if;
		else
			index <= index;
		end if;
	end if;
		
	

end process;
end behav; behav;


			
