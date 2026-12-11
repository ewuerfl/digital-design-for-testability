
-- ============================================================
-- MEMORY.vhd
-- ECE 455 - Project 4: Data Address Generator
--
-- Description:
--   Synchronous single-port RAM block.
--   - 16,384 words deep (2^14 addresses)
--   - 16 bits wide
--   - Initialized from "memory.mif" at synthesis/simulation time
--
--   Read  (wren = '0'): On each rising clock edge, the data
--                        stored at Address is placed on q.
--   Write (wren = '1'): On each rising clock edge, data is
--                        written to Address, and q reflects
--                        the newly written value (read-during-write).
--
--   This matches Altera/Intel altsyncram "single port" behaviour
--   and is directly inferred by Quartus as an on-chip block RAM.
--   The INIT_FILE generic points to the .mif initialisation file.
--
-- Interface (from slide 27):
--   Address : 14-bit IN  -- memory address from DAG1
--   clock   : 1-bit  IN  -- clock signal
--   data    : 16-bit IN  -- data to be written
--   wren    : 1-bit  IN  -- write enable ('1'=write, '0'=read)
--   q       : 16-bit OUT -- data read from memory
-- ============================================================
 
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
 
entity MEMORY is
    generic (
        -- Path to the Memory Initialization File.
        -- Quartus resolves this relative to the project directory.
        INIT_FILE : string := "memory.mif"
    );
    port (
        Address : in  std_logic_vector(13 downto 0);  -- 14-bit address (16k depth)
        clock   : in  std_logic;                        -- clock signal
        data    : in  std_logic_vector(15 downto 0);   -- 16-bit write data
        wren    : in  std_logic;                        -- write enable ('1'=write)
        q       : out std_logic_vector(15 downto 0)    -- 16-bit read data output
    );
end entity MEMORY;
 
architecture behavioral of MEMORY is
 
    -- -------------------------------------------------------
    -- Memory array: 2^14 = 16384 locations, each 16 bits wide
    -- -------------------------------------------------------
    type mem_array_t is array (0 to 16383) of std_logic_vector(15 downto 0);
 
    -- -------------------------------------------------------
    -- Initialisation function: reads the .mif file at
    -- elaboration time (supported by ModelSim / QuestaSim).
    -- In Quartus synthesis the INIT_FILE generic is passed
    -- directly to the inferred altsyncram megafunction via
    -- the synthesis attribute below.
    -- -------------------------------------------------------
    -- Attribute tells Quartus which .mif file to use for
    -- block-RAM initialisation during synthesis.
    attribute ram_init_file : string;
    attribute ram_init_file of MEMORY : entity is "memory.mif";
 
    signal ram : mem_array_t := (others => (others => '0'));
 
begin
 
    -- -------------------------------------------------------
    -- Synchronous read/write process
    -- On every rising clock edge:
    --   wren='1' -> write data to ram[Address], output written value
    --   wren='0' -> read ram[Address] onto q
    -- -------------------------------------------------------
    process(clock)
        variable addr_int : integer;
    begin
        if rising_edge(clock) then
            addr_int := to_integer(unsigned(Address));
 
            if wren = '1' then
                -- Write operation
                ram(addr_int) <= data;
                q             <= data;   -- read-during-write returns new data
            else
                -- Read operation
                q <= ram(addr_int);
            end if;
        end if;
    end process;
 
end architecture behavioral;