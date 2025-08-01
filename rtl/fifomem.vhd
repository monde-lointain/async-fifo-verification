library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifomem is
  generic ( DSIZE : natural := 4;
            ASIZE : natural := 8 );
  port ( wclk, wclken, wfull : in  std_ulogic; 
         waddr, raddr        : in  std_ulogic_vector(DSIZE-1 downto 0);
         wdata               : in  std_ulogic_vector(ASIZE-1 downto 0);
         rdata               : out std_ulogic_vector(ASIZE-1 downto 0) );
end entity fifomem;

architecture rtl of fifomem is
  constant DEPTH : natural := 2 ** ASIZE;
  type mem_type is array (0 to DEPTH-1) of std_ulogic_vector(ASIZE-1 downto 0);
  signal mem : mem_type;
begin
  rdata <= mem(to_integer(unsigned(raddr)));

  write : process (wclk) is
  begin
    if rising_edge(wclk) then
      if (wclken = '1') and (wfull = '0') then
        mem(to_integer(unsigned(waddr))) <= wdata;
      end if;
    end if;
  end process write;
end architecture rtl;
