-- ============================================================
-- Program Sequencer (Top Level)
-- ECE 455 - Project 5: DSP Integration
--
-- Rebuilt following Lab 3 logic:
--   - Instruction bits decoded directly (Inst(23:19), Inst(23:18))
--   - ASTAT passed as packed 8-bit status vector
--   - Condition_Logic uses s selector to switch between
--     branch condition (s=1) and loop termination condition (s=0)
--   - Next_Address_Selector drives 4-to-1 mux:
--       "00"=interrupt, "01"=PC stack, "10"=PC+1, "11"=IR addr
--
-- Port map matches Lab 3 top.vhd entity ProgramSequencer
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity ProgramSequencer is
    port (
        CLK       : in    std_logic;
        Reset     : in    std_logic;
        En        : in    std_logic;
        -- Instruction word (from Program Memory via PMD bus)
        Inst      : in    std_logic_vector(23 downto 0);
        -- ASTAT status flags packed: (0)=AZ,(1)=AN,(2)=AV,(3)=AC,(4)=AS,(6)=MV
        ASTAT     : in    std_logic_vector(7 downto 0);
        -- Jump / loop targets extracted from instruction by controller
        AddJump   : in    std_logic_vector(13 downto 0);  -- direct jump target
        AddTC     : in    std_logic_vector(17 downto 0);  -- loop: last_addr(17:4) + term_cond(3:0)
        IRAddress : in    std_logic_vector(13 downto 0);  -- interrupt vector
        -- Program Memory Address output
        PMA_out   : out   std_logic_vector(13 downto 0)
    );
end entity ProgramSequencer;

architecture structural of ProgramSequencer is

    -- --------------------------------------------------------
    -- Component declarations (all fixed from Lab 3)
    -- --------------------------------------------------------
    component Condition_Logic is
        port (
            cond_code : in  std_logic_vector(3 downto 0);
            loop_cond : in  std_logic_vector(3 downto 0);
            CE        : in  std_logic;
            status    : in  std_logic_vector(7 downto 0);
            s         : in  std_logic;
            cond      : out std_logic
        );
    end component;

    component Next_Address_Selector is
        port (
            rs       : in  std_logic;
            cond     : in  std_logic;
            Inst     : in  std_logic_vector(23 downto 0);
            LastInst : in  std_logic;
            add_sel  : out std_logic_vector(1 downto 0)
        );
    end component;

    component Next_Address_Mux is
        port (
            Inp1, Inp2, Inp3, Inp4 : in  std_logic_vector(13 downto 0);
            Sel                    : in  std_logic_vector(1 downto 0);
            Outp                   : out std_logic_vector(13 downto 0)
        );
    end component;

    component Program_Counter is
        port (
            clk    : in  std_logic;
            rs     : in  std_logic;
            input  : in  std_logic_vector(13 downto 0);
            output : out std_logic_vector(13 downto 0)
        );
    end component;

    component increment is
        port (
            clk      : in  std_logic;
            reset    : in  std_logic;
            En       : in  std_logic;
            pc_in    : in  std_logic_vector(13 downto 0);
            incr_out : out std_logic_vector(13 downto 0)
        );
    end component;

    component PC_Stack is
        port (
            clk       : in  std_logic;
            data_in   : in  std_logic_vector(13 downto 0);
            data_out  : out std_logic_vector(13 downto 0);
            push      : in  std_logic;
            pop       : in  std_logic;
            reset     : in  std_logic;
            overflow  : out std_logic;
            underflow : out std_logic
        );
    end component;

    component Loop_Stack is
        port (
            clk       : in  std_logic;
            data_in   : in  std_logic_vector(17 downto 0);
            data_out  : out std_logic_vector(17 downto 0);
            push      : in  std_logic;
            pop       : in  std_logic;
            reset     : in  std_logic;
            overflow  : out std_logic;
            underflow : out std_logic
        );
    end component;

    component Count_Stack is
        port (
            clk       : in  std_logic;
            data_in   : in  std_logic_vector(13 downto 0);
            data_out  : out std_logic_vector(13 downto 0);
            push      : in  std_logic;
            pop       : in  std_logic;
            reset     : in  std_logic;
            overflow  : out std_logic;
            underflow : out std_logic
        );
    end component;

    component loop_comparator is
        port (
            next_inst : in  std_logic_vector(13 downto 0);
            last_inst : in  std_logic_vector(13 downto 0);
            clk       : in  std_logic;
            isLast    : out std_logic
        );
    end component;

    -- --------------------------------------------------------
    -- Internal signals
    -- --------------------------------------------------------
    signal pc_out       : std_logic_vector(13 downto 0);  -- current PC
    signal incr_out     : std_logic_vector(13 downto 0);  -- PC + 1
    signal na_out       : std_logic_vector(13 downto 0);  -- next address from mux
    signal add_sel      : std_logic_vector(1 downto 0);   -- mux select from NAS

    -- Stack outputs
    signal pc_stack_out : std_logic_vector(13 downto 0);
    signal ls_out       : std_logic_vector(17 downto 0);

    -- Loop comparator
    signal isLast       : std_logic;
    signal last_addr    : std_logic_vector(13 downto 0);  -- from loop stack top
    signal loop_tc      : std_logic_vector(3 downto 0);   -- term cond from loop stack top

    -- Condition logic
    signal cond_sig     : std_logic;
    signal CE_sig       : std_logic := '0';  -- counter expired (simplified: always 0)
    signal s_sel        : std_logic;         -- '1'=branch cond, '0'=loop term cond

    -- Stack push/pop control (decoded from instruction)
    signal pc_push      : std_logic;
    signal pc_pop       : std_logic;
    signal ls_push      : std_logic;
    signal ls_pop       : std_logic;
    signal cs_push      : std_logic;
    signal cs_pop       : std_logic;

    -- Stack overflow/underflow (unused in simulation but needed for port map)
    signal pc_ov, pc_un : std_logic;
    signal ls_ov, ls_un : std_logic;
    signal cs_ov, cs_un : std_logic;

    -- Condition code fields extracted from instruction
    signal cond_code    : std_logic_vector(3 downto 0);
    signal loop_cond    : std_logic_vector(3 downto 0);

begin
    -- --------------------------------------------------------
    -- Extract condition codes from instruction word
    -- For conditional jump:  Inst(16:13) = condition code
    -- For DO UNTIL:          AddTC(3:0)  = termination condition
    -- --------------------------------------------------------
    cond_code <= Inst(16 downto 13);
    loop_cond <= AddTC(3 downto 0);

    -- Loop stack top: last_addr is bits(17:4), term_cond is bits(3:0)
    last_addr <= ls_out(17 downto 4);
    loop_tc   <= ls_out(3 downto 0);

    -- s_sel: '1' when evaluating a normal branch condition,
    --        '0' when evaluating DO UNTIL termination condition
    s_sel <= '0' when (Inst(23 downto 18) = "000101") else '1';

    -- --------------------------------------------------------
    -- Stack push/pop decode from instruction bits
    --
    -- Inst(23:19) = "00010" → Call subroutine: push PC+1 to PC stack
    -- Inst(23:19) = "00100" → Return:          pop PC stack
    -- Inst(23:18) = "000101"→ DO UNTIL setup:  push loop info to Loop stack
    --              at last inst + exit:         pop both stacks
    -- --------------------------------------------------------
    process(Inst, isLast, cond_sig)
    begin
        -- defaults
        pc_push <= '0';
        pc_pop  <= '0';
        ls_push <= '0';
        ls_pop  <= '0';
        cs_push <= '0';
        cs_pop  <= '0';

        if Inst(23 downto 19) = "00010" then
            -- CALL: push return address (PC+1) onto PC stack
            pc_push <= '1';

        elsif Inst(23 downto 19) = "00100" then
            -- RETURN: pop PC stack
            pc_pop  <= '1';

        elsif Inst(23 downto 18) = "000100" then
            -- DO UNTIL setup: push loop stack and PC stack
            ls_push <= '1';
            pc_push <= '1';

        elsif Inst(23 downto 18) = "000101" then
            -- Inside DO UNTIL: check last instruction
            if isLast = '1' and cond_sig = '1' then
                -- Exit loop: pop both stacks
                ls_pop <= '1';
                pc_pop <= '1';
            end if;
        end if;
    end process;

    -- --------------------------------------------------------
    -- Component instantiations
    -- --------------------------------------------------------

    -- Program Counter
    PC_INST: Program_Counter port map(
        clk    => CLK,
        rs     => Reset,
        input  => na_out,
        output => pc_out
    );

    -- Incrementer (PC + 1)
    INC_INST: increment port map(
        clk      => CLK,
        reset    => Reset,
        En       => En,
        pc_in    => pc_out,
        incr_out => incr_out
    );

    -- PC Stack (stores return addresses and top-of-loop addresses)
    PC_S: PC_Stack port map(
        clk       => CLK,
        data_in   => incr_out,   -- push PC+1 (return addr / loop start)
        data_out  => pc_stack_out,
        push      => pc_push,
        pop       => pc_pop,
        reset     => Reset,
        overflow  => pc_ov,
        underflow => pc_un
    );

    -- Loop Stack (stores last_addr + term_cond for DO UNTIL)
    LS_INST: Loop_Stack port map(
        clk       => CLK,
        data_in   => AddTC,       -- 18-bit: last_addr(17:4) + term_cond(3:0)
        data_out  => ls_out,
        push      => ls_push,
        pop       => ls_pop,
        reset     => Reset,
        overflow  => ls_ov,
        underflow => ls_un
    );

    -- Count Stack (stores CNTR for nested loops - driven by controller)
    CS_INST: Count_Stack port map(
        clk       => CLK,
        data_in   => (others => '0'),
        data_out  => open,
        push      => cs_push,
        pop       => cs_pop,
        reset     => Reset,
        overflow  => cs_ov,
        underflow => cs_un
    );

    -- Loop Comparator (detects last instruction of loop)
    LC_INST: loop_comparator port map(
        next_inst => pc_out,
        last_inst => last_addr,
        clk       => CLK,
        isLast    => isLast
    );

    -- Condition Logic
    CL_INST: Condition_Logic port map(
        cond_code => cond_code,
        loop_cond => loop_tc,
        CE        => CE_sig,
        status    => ASTAT,
        s         => s_sel,
        cond      => cond_sig
    );

    -- Next Address Selector
    NAS_INST: Next_Address_Selector port map(
        rs       => Reset,
        cond     => cond_sig,
        Inst     => Inst,
        LastInst => isLast,
        add_sel  => add_sel
    );

    -- Next Address Mux (4-to-1)
    -- "00"=interrupt, "01"=PC stack (loop/return), "10"=PC+1, "11"=IR jump addr
    NAM_INST: Next_Address_Mux port map(
        Inp1 => IRAddress,    -- "00": interrupt vector
        Inp2 => pc_stack_out, -- "01": PC stack top (return / loop back)
        Inp3 => incr_out,     -- "10": PC + 1 (sequential)
        Inp4 => AddJump,      -- "11": direct jump target from IR
        Sel  => add_sel,
        Outp => na_out
    );

    -- Drive PMA output
    PMA_out <= pc_out;

end architecture structural;
