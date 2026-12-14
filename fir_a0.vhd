library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.fx_pkg.all;
entity fir_a0 is
  port (clk : in std_logic; x_in : in s16; y_out : out signed(34 downto 0));
end entity;
architecture rtl of fir_a0 is
  constant W : s16_arr := (to_signed(27135,16), to_signed(-1264,16), to_signed(6054,16), to_signed(-1380,16), to_signed(925,16));
  signal xr : s16_arr := (others => (others => '0'));
  signal xv : s16_arr;
begin
  xv(0) <= x_in;
  g : for k in 1 to 4 generate xv(k) <= xr(k); end generate;
  y_out <= dot(W, xv);
  process (clk) begin
    if rising_edge(clk) then
      xr(1) <= x_in;
      for k in 2 to 4 loop xr(k) <= xr(k-1); end loop;
    end if;
  end process;
end architecture;
