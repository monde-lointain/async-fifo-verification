-- Asynchronous FIFO based on the design shown in: Cliff Cummings - Simulation
-- and synthesis techniques for asynchronous FIFO design
library ieee; 
use ieee.std_logic_1164.all;

entity fifo1 is
  generic ( DSIZE: natural := 8;
            ASIZE: natural := 4 );
  port ( wclk, winc, wrst_n : in  std_ulogic; 
         rclk, rinc, rrst_n : in  std_ulogic; 
         wdata              : in  std_ulogic_vector(DSIZE-1 downto 0);
         rdata              : out std_ulogic_vector(DSIZE-1 downto 0);
         wfull              : out std_ulogic;
         rempty             : out std_ulogic );
end entity fifo1;

architecture struct of fifo1 is
  signal waddr, raddr                    : std_ulogic_vector(ASIZE-1 downto 0);
  signal wptr, rptr, wq2_rptr, rq2_wptr  : std_ulogic_vector(ASIZE   downto 0);
  signal wfull_i                         : std_ulogic;
begin
  sync_r2w : entity work.sync_r2w(rtl)
    port map ( wclk => wclk, wrst_n => wrst_n, rptr => rptr, 
               wq2_rptr => wq2_rptr ); 

  sync_w2r : entity work.sync_w2r(rtl)
    port map ( rclk => rclk, rrst_n => rrst_n, wptr => wptr, 
               rq2_wptr => rq2_wptr ); 

  fifomem : entity work.fifomem(rtl)
    port map ( wclk => wclk, wclken => winc, wfull => wfull_i, waddr => waddr, 
               raddr => raddr, wdata => wdata, rdata => rdata );  

  rptr_empty : entity work.rptr_empty(rtl)
    port map ( rclk => rclk, rinc => rinc, rrst_n => rrst_n,
               rq2_wptr => rq2_wptr, rempty => rempty, raddr => raddr,
               rptr => rptr );

  wptr_full : entity work.wptr_full(rtl)
    port map ( wclk => wclk, winc => winc, wrst_n => wrst_n,
               wq2_rptr => wq2_rptr, wfull => wfull_i, waddr => waddr,
               wptr => wptr );

  wfull <= wfull_i;
end architecture struct;
