use ieee.std_logic1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

Entity ProgramSequencer is
	Port ( DMD: inout std_logic_vector( 15 downto 0);
	       Inst: in std_logic_vector(23 downto 0);
	       ASTAT: in std_logic_vector( 7 downto 0);
	       Sel: in std_logic_vector( 1 downto 0); --Sel 1 is for counter mux, Sel 0 for loop mux
	       CLK: in std_logic;
	       Load: in std_logic_vector( 2 downto 0);
	       Reset: in std_logic;
 	       En: in std_logic;
		TSB_Ctr: in std_logic_vector(2 downto 0);
		PMA: in std_logic_vector(13 downto 0);
		PMD: in std_logic_vector(23 downto 0);
		CC: in std_logic_vector(3 downto 0);
		AddJump: in std_logic_vector(13 downto 0);
		AddTC: in std_logic_vector(17 downto 0);
		IRAddress: in std_logic_vector(13 downto 0)
		);
	end ProgramSequencer;

Architecture struct of ProgramSequencer is

Component Loop_Stack is
	port( clk: in std_logic; --CLK for stack
	      data_in: in std_logic_vector(17 downto 0); --Data being pushed
 	      data_out: out std_logic_vector(17 downto 0); --Data being popped
	      push, pop: in std_logic;
	      reset: in std_logic;
	      overflow: out std_logic;
	      underflow: out std_logic
	      );
	end Component Loop_Stack;

Component Count_Stack is
	port( clk: in std_logic; --CLK for stack
		data_in: in std_logic_vector(13 downto 0); --Data being pushed
		data_out: out std_logic_vector(13 downto 0); --Data being pushed
		push, pop: in std_logic;
	        reset: in std_logic;
	        overflow: out std_logic;
	        underflow: out std_logic
		);
end Component Count_Stack;

Component Counter is
	port( clk : In std_logic;
		data_in: in std_logic_vector(13 downto 0);

Component PC_Stack is
	port( clk : in std_logic; -- CLK for stack
			data_in : in std_logic_vector(13 downto 0); -- Data being pushed
			data_out : out std_logic_vector(13 downto 0); -- Data being popped
			push, pop : in std_logic;
			reset : in std_logic;
			overflow : out std_logic -- Equal to 1 when stack is full
			underflow : out std_logic -- Equal to 1 when stack is empty
	);
end Component PC_Stack;

Component Condition_Logic is
	port( cond_code : in std_logic_vector(3 downto 0); 
			loop_cond : in std_logic_vector(3 downto 0); 
			ce : in std_logic;
			status : in std_logic_vector(3 downto 0);
			s : out std_logic;
			cond : out std_logic 
	);
end Component Condition_Logic;

component increment is
	port( clk : in std_logic;
			reset,En : in std_logic
			inc_out : out std_logic_vector(13 downto 0); -- increment output (next address to mux)
			);
end Component increment;

Component loop_comparator is	
	port ( next_inst, last_inst : in std_logic_vector(13 downto 0);
			clk : in std_logic;
			isLast : out std_logic
		);
end Component loop_comparator;

Component Next_Address_Selector is
	port ( rs, cond : IN std_logic;
		Inst : IN std_logic_vector(23 downto 0);
		LastInst : IN std_logic;
		add_sel : OUT std_logic_vector(1 downto 0)
	);
end Component Next_Address_Selector;

Component loop_counter is	
	port( cntr_in : in std_logic_vector(13 downto 0); -- Data input
			clk, load: in std_logic;
			CE: out std_logic;
			cntr_out: std_logic_vector(13 downto 0) -- Data output
	);
end Component loop_counter;

Component Program_Counter is
	port( clk, rs : IN std_logic;
	      input : IN std_logic_vector(13 downto 0);
	      output : OUT std_logic vector(13 downto 0)
	);
end Component Program_Counter;

Component Multiplexer14 is
	port( Inp1, Inp2 : in std_logic_vector(13 downto 0);
		Sel : in std_logic;
		Outp : out std_logic_vector(13 downto 0);
	);
end Component Multiplexer14;

Component Next_Address_Mux is
	port( Inp1, Inp2, Inp3, Inp4 : in std_logic_vector(13 downto 0);
		Sel : in std_logic_vector(1 downto 0);
		Outp : out std_logic_vector(13 downto 0)
	);
end Component Next_Address_Mux;

Component TriStateBuffer14 is
	port( Data : in std_logic_vector(13 downto 0);
		En : in std_logic;
		Outp : out std_logic_vector(13 downto 0)
	);
end Component TriStateBuffer14;

Component Register14 is
	port( Inp : in std_logic_vector(13 downto 0);
		Load, Clk, reset : in std_logic;
		Outp : out std_logic_vector(13 downto 0)
	);
end Component Register14;

Component TriStateBuffer14to16 is
	port( Data : in std_logic_vector(13 downto 0);
			En : in std_logic;
			output : out std_logic_vector(15 downto 0)
	);
end Component TriStateBuffer14to16;

Component Stack_Controller is
	port( clk, reset : in std_logic;
			PMD: in std_logic_vector(23 downto 0);
			CE, cond : in std_logic;
			add_sel : out std_logic_vector(1 downto 0); -- next address selector 
			push, pop: out std_logic_vector(2 downto 0); -- Push or pop signals for stacks: Count, Status, PC and loop
			rs: out std_logic_vector(2 downto 0);
			overflow: in std_logic_vector(2 downto 0);
			underflow: in std_logic_vector(2 downto 0)
	);
end Component Stack_Controller;

-- signals for it\
signal CE, ps7: std_logic; -- these signals indicate counter expired and loop condition tested\
signal ps8: std_logic_vector(1 downto 0); -- output from next address selector\

-- index 0 = count stack, index 1 = loop stack, index 2 is pc stack\
signal push, pop, rs, Over, Under: std_logic_vector(2 downto 0);



-- port map examples\
StackControl: Stack_Controller port map(CLK, Reset, PMD, CE, ps7, ps8, push, pop, rs, Over, Under);


signal ps1, ps2, ps3, ps4, ps9, ps11,  ps12, ps13, ps15: std_logic_vector(13 downto 0);
signal ps5: std_logic_vector(17 downto 0);
signal ls_out: std_logic_vector(17 downto 0);
signal ps6: std_logic;signal t_pMa: std_logic_vector(13 downto 0) := "0000000000000";
signal cond : std_logic;
signal na_out : std_logic_vector(13 downto 0);
signal pc_stack_out : std_logic_vector(13 downto 0);
signal count_stack_out : std_logic_vector(13 downto 0);
signal count_mux_out : std_logic_vector(13 downto 0);
--------------- implementation -------------------------

cond_l : ConditionLogic port map(
	cond_code => Inst(3 downto 0),
	loop_cond => ls_out(17 downto 14),
	status => ASTAT(6 downto 0),
	CE => CE,
	s => ASTAT(7),
	cond => cond;
);

	


count_s : Count_Stack port map(
	clk => stack_clk,
	data_in => count_out,
	data_out=> count_stack_out,
	push => push(2),
	pop => pop(2),
	reset => rs(2),
	overflow => Over(2),
	underflow => Under(2);
);

count_mux : Multiplexer14 port map(
	Inp1 => DMD (13 downto 0),
	Inp2 => count_stack_out,
	Sel => Sel(1),
	Outp => count_mux_out;
);
	
counter : loop_counter port map(
	clk => CLK,
	cntr_in => count_mux_out,
	CE => CE,
	load => Load,
	cntr_out => count_out
);

pc: Program_Counter port map(
	clk => CLK,
	rs => reset,
	input => pc_mux_out,
	output=> 
);
pc_s: PC_Stack port map(
	clk => stack_clk,
	data_in => inc_out,
	data_out=> pc_stack_out,
	push => push(1),
	pop => pop(1),
	reset => rs(1),
	overflow => Over(1),
	underflow => Under(1);
);

loop_s: Loop_Stack port map(
	clk => stack_clk,
	data_in => AddTC,
	data_out=> ls_out,
	push => push(0),
	pop  => pop(0),
	reset => rs(0),
	overflow => Over(0),
	underflow => Under(0);
);


na_sel: NextAddressSelector port map(
	rs => rs,
	Clk => CLK,
	cond => cond,
	Inst => Inst,
	LastInst => last_inst,
	add_sel => add_sel;
);

na_mux: Next_Address_Mux port map(
	Inp1 => interrupt_sig,
	Inp2 => pc_stack_out,
	Inp3 => pc1_out,
	Inp4 => add_jump,
	Sel  => add_sel,
	Outp => na_out;
);

--stack_controller: Stack_Controller port map(
	--CE => CE,
--	PMD => PMD_out,
	--push => push,
--	pop => pop,
--	overflow => Over,
--	underflow => Under,
--	rs => rs,
--	cond => cond,
--	clk => stack_clk,
--	reset => reset;
--);





end struct;
