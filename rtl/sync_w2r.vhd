library ieee;
use ieee.std_logic_1164.all;

entity sync_w2r is
  generic ( ASIZE : natural := 4 );
  port ( rclk, rrst_n : in  std_ulogic; 
         wptr         : in  std_ulogic_vector(ASIZE downto 0);
         rq2_wptr     : out std_ulogic_vector(ASIZE downto 0) );
end entity sync_w2r;

architecture rtl of sync_w2r is
  signal rq1_wptr : std_ulogic_vector(ASIZE downto 0);
begin
  sync : process (rclk, rrst_n) is
  begin
    if rrst_n = '0' then
      rq1_wptr <= (others => '0'); 
      rq2_wptr <= (others => '0'); 
    elsif rising_edge(rclk) then
      rq1_wptr <= wptr;
      rq2_wptr <= rq1_wptr; 
    end if;
  end process sync;
end architecture rtl;
