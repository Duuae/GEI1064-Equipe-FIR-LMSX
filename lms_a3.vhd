library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.fx_pkg.all;
entity lms_a3 is
  port (clk : in std_logic; x_in, d_in : in s16; y_out, e_out : out s16;
        w0, w1, w2, w3, w4 : out s16);
end entity;
architecture rtl of lms_a3 is
  type p_t is array (0 to 4) of signed(31 downto 0);
  signal xr, w : s16_arr := (others => (others => '0'));
  signal wd1, wd2, wd3 : s16_arr := (others => (others => '0'));
  type xd_t is array (1 to 5) of s16_arr;
  signal xd : xd_t := (others => (others => (others => '0')));
  signal pr : p_t := (others => (others => '0'));       -- coupe 1
  signal rcy : s16 := (others => '0');                  -- coupe 2
  signal d1, d2 : s16 := (others => '0');
  signal ge : s16_arr := (others => (others => '0'));   -- ge(0..2) = g retarde de 1..3
  signal xv : s16_arr;
  signal y_c, e_c, g_c : s16;
  signal ssum : signed(34 downto 0);
begin
  xv(0) <= x_in;
  gx : for k in 1 to 4 generate xv(k) <= xr(k); end generate;
  ssum <= resize(pr(0), 35) + resize(pr(1), 35) + resize(pr(2), 35) + resize(pr(3), 35) + resize(pr(4), 35);
  y_c <= rnd_sat(ssum, 14);
  e_c <= sat16(resize(d2, 17) - resize(rcy, 17));
  g_c <= rnd_sat(e_c, 2);
  y_out <= rcy; e_out <= e_c;
  w0 <= w(0); w1 <= w(1); w2 <= w(2); w3 <= w(3); w4 <= w(4);
  process (clk) begin
    if rising_edge(clk) then
      xr(1) <= x_in;
      for k in 2 to 4 loop xr(k) <= xr(k-1); end loop;
      wd1 <= w; wd2 <= wd1; wd3 <= wd2;
      for i in 0 to 4 loop pr(i) <= wd3(i) * xv(i); end loop;
      rcy <= y_c; d1 <= d_in; d2 <= d1;
      xd(1) <= xv;
      for j in 2 to 5 loop xd(j) <= xd(j-1); end loop;
      ge(0) <= g_c; ge(1) <= ge(0); ge(2) <= ge(1);
      for i in 0 to 4 loop w(i) <= upd(w(i), ge(2), xd(5)(i)); end loop;
    end if;
  end process;
end architecture;
