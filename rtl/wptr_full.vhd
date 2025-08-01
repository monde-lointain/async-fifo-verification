library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity wptr_full is
  generic ( ASIZE : natural := 4 );
  port ( wclk, winc, wrst_n : in  std_ulogic; 
         wq2_rptr           : in  std_ulogic_vector(ASIZE downto 0);
         wfull              : out std_ulogic; 
         waddr              : out std_ulogic_vector(ASIZE-1 downto 0);
         wptr               : out std_ulogic_vector(ASIZE downto 0) );
end entity wptr_full;

architecture rtl of wptr_full is
  signal wbin, wbin_inc, wbinnext, wgraynext : unsigned(ASIZE downto 0);
  signal wfull_val, wfull_reg                : std_ulogic;
begin
  update_pointers : process (wclk, wrst_n)
  begin
    if wrst_n = '0' then
      wbin <= (others => '0');
      wptr <= (others => '0');
    elsif rising_edge(wclk) then
      wbin <= wbinnext;
      wptr <= std_ulogic_vector(wgraynext);
    end if;
  end process update_pointers;

  waddr     <= std_ulogic_vector(wbin(ASIZE-1 downto 0));
  wbinnext  <= wbin + wbin_inc; 
  wgraynext <= (wbinnext srl 1) xor wbinnext;
  -- Simplified version of the three necessary full tests:
  --   wfull_val <= '1' when (
  --     wgraynext(ASIZE) /= wq2_rptr(ASIZE) and
  --     wgraynext(ASIZE-1) /= wq2_rptr(ASIZE-1) and
  --     wgraynext(ASIZE-2 downto 0) = wq2_rptr(ASIZE-2 downto 0)
  --   ) else '0';
  wfull_val <= '1' when (
    wgraynext = unsigned((not wq2_rptr(ASIZE downto ASIZE-1)) & wq2_rptr(ASIZE-2 downto 0))
  ) else '0';

  set_full : process (wclk, wrst_n)
  begin
    if wrst_n = '0' then 
      wfull_reg <= '0';
    elsif rising_edge(wclk) then
      wfull_reg <= wfull_val;
    end if;
  end process set_full;

  -- wbin_inc = (winc & ~wfull_reg);
  wbin_inc <= to_unsigned(1, ASIZE+1) when (
    (winc and not wfull_reg) = '1'
  ) else to_unsigned(0, ASIZE+1);
  wfull <= wfull_reg;
end architecture rtl;

