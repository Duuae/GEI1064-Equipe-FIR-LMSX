library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.fx_pkg.all;
entity tb_fir_a0 is end entity;
architecture sim of tb_fir_a0 is
  signal clk : std_logic := '0';
  signal x_in, d_in : s16 := (others => '0');
  signal y_out : signed(34 downto 0);
begin
  dut : entity work.fir_a0 port map (clk=>clk, x_in=>x_in, y_out=>y_out);
  process
    file fin : text open read_mode is "data.txt";
    file fout : text open write_mode is "out_fir_a0.txt";
    variable l : line; variable xi, di : integer;
  begin
    for n in 0 to 1999 loop
      readline(fin, l); read(l, xi); read(l, di);
      x_in <= to_signed(xi, 16); d_in <= to_signed(di, 16);
      wait for 1 ns;
      l := new string'("");
      write(l, to_integer(y_out(34 downto 4))); write(l, string'(" ")); write(l, to_integer(unsigned(y_out(3 downto 0))));
      writeline(fout, l);
      clk <= '1'; wait for 5 ns; clk <= '0'; wait for 4 ns;
    end loop;
    wait;
  end process;
end architecture;
