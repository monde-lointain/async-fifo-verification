library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rptr_empty is
  generic ( ASIZE : natural := 4 );
  port ( rclk, rinc, rrst_n : in  std_ulogic; 
         rq2_wptr           : in  std_ulogic_vector(ASIZE downto 0);
         rempty             : out std_ulogic; 
         raddr              : out std_ulogic_vector(ASIZE-1 downto 0);
         rptr               : out std_ulogic_vector(ASIZE   downto 0) );
end entity rptr_empty;

architecture rtl of rptr_empty is
  signal rbin, rbin_inc, rbinnext, rgraynext : unsigned(ASIZE downto 0);
  signal rempty_val, rempty_reg              : std_ulogic;
begin
  update_pointers : process (rclk, rrst_n)
  begin
    if rrst_n = '0' then 
      rbin <= (others => '0');
      rptr <= (others => '0');
    elsif rising_edge(rclk) then
      rbin <= rbinnext;
      rptr <= std_ulogic_vector(rgraynext);
    end if;
  end process update_pointers;

  raddr      <= std_ulogic_vector(rbin(ASIZE-1 downto 0));
  rbinnext   <= rbin + rbin_inc;
  rgraynext  <= (rbinnext srl 1) xor rbinnext;
  rempty_val <= '1' when rgraynext = unsigned(rq2_wptr) else '0';

  set_empty : process (rclk, rrst_n)
  begin
    if rrst_n = '0' then 
      rempty_reg <= '0';
    elsif rising_edge(rclk) then
      rempty_reg <= rempty_val;
    end if;
  end process set_empty;

  rbin_inc <= to_unsigned(1, ASIZE+1) when (rinc and not rempty_reg) = '1' else to_unsigned(0, ASIZE+1);
  rempty   <= rempty_reg;
end architecture rtl;

