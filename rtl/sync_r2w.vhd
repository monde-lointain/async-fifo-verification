library ieee;
use ieee.std_logic_1164.all;

entity sync_r2w is
  generic ( ASIZE : natural := 4 );
  port ( wclk, wrst_n : in  std_ulogic; 
         rptr         : in  std_ulogic_vector(ASIZE downto 0);
         wq2_rptr     : out std_ulogic_vector(ASIZE downto 0) );
end entity sync_r2w;

architecture rtl of sync_r2w is
  signal wq1_rptr : std_ulogic_vector(ASIZE downto 0);
begin
  sync : process (wclk, wrst_n) is
  begin
    if wrst_n = '0' then
      wq1_rptr <= (others => '0'); 
      wq2_rptr <= (others => '0'); 
    elsif rising_edge(wclk) then
      wq1_rptr <= rptr;
      wq2_rptr <= wq1_rptr; 
    end if;
  end process sync;
end architecture rtl;
