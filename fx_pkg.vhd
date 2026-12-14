library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package fx_pkg is
  subtype s16 is signed(15 downto 0);
  type s16_arr is array (0 to 4) of s16;
  function sat16(v : signed) return s16;
  function rnd_sat(v : signed; sh : natural) return s16;
  function dot(a : s16_arr; b : s16_arr) return signed;
  function upd(w : s16; g : s16; x : s16) return s16;
end package;
package body fx_pkg is
  -- saturation a 16 bits (Q2.14)
  function sat16(v : signed) return s16 is
    variable r : s16;
  begin
    if v > to_signed(32767, v'length) then r := to_signed(32767, 16);
    elsif v < to_signed(-32768, v'length) then r := to_signed(-32768, 16);
    else r := resize(v, 16); end if;
    return r;
  end function;
  -- arrondi au plus proche (egalite vers l'infini) puis saturation, supprime sh bits fractionnaires
  function rnd_sat(v : signed; sh : natural) return s16 is
    variable a, t : signed(v'length downto 0);
  begin
    a := resize(v, v'length + 1);
    if a >= 0 then
      t := shift_right(a + to_signed(2**(sh-1), a'length), sh);
    else
      t := -shift_right((-a) + to_signed(2**(sh-1), a'length), sh);
    end if;
    return sat16(t);
  end function;
  -- somme de 5 produits, precision complete (35 bits)
  function dot(a : s16_arr; b : s16_arr) return signed is
    variable s : signed(34 downto 0) := (others => '0');
  begin
    for i in 0 to 4 loop
      s := s + resize(a(i) * b(i), 35);
    end loop;
    return s;
  end function;
  -- w + g*x en precision complete puis arrondi/saturation Q2.14
  function upd(w : s16; g : s16; x : s16) return s16 is
    variable s : signed(33 downto 0);
  begin
    s := shift_left(resize(w, 34), 14) + resize(g * x, 34);
    return rnd_sat(s, 14);
  end function;
end package body;
