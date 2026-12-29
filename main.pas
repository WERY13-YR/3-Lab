program Simpson;

uses crt;

var
  a, b, step, h, s, exact, err, rel, root: real;
  n, i, cur: integer;
  k: char;
  limitsOk, stepOk, sOk, exactOk: boolean;

function Y(x: real): real;
begin
  Y := 2*x*x*x - x*x + x + 15;
end;

function Primitive(x: real): real;
begin
  Primitive := 2*(x*x*x*x/4) - x*x*x/3 + x*x/2 + 15*x;
end;

function FindRoot: real;
var
  lo, hi, mid: real;
  j: integer;
begin
  lo := -10;
  hi := 0;

  for j := 1 to 100 do
  begin
    mid := (lo + hi) / 2;

    if Y(mid) < 0 then
      lo := mid
    else
      hi := mid;
  end;

  FindRoot := mid;
end;

function ReadNumber(msg: string; var v: real): boolean;
var
  t: string;
  code: word;
begin
  ReadNumber := false;
  write(msg);
  readln(t);

  if pos(',', t) > 0 then
    writeln('Ошибка: дробные числа вводите через точку, например 0.5')
  else
  begin
    val(t, v, code);

    if (code = 0) and (v >= -10000) and (v <= 10000) then
      ReadNumber := true
    else
      writeln('Ошибка: введите число от -10000 до 10000');
  end;
end;

begin
  root := FindRoot;
  limitsOk := false;
  stepOk := false;
  sOk := false;
  exactOk := false;
  cur := 1;

  repeat
    ClrScr;
    writeln('<<<<<<<<<< МЕНЮ >>>>>>>>>>');
    writeln;

    if cur = 1 then writeln('-> Ввод границ')          else writeln('   Ввод границ');
    if cur = 2 then writeln('-> Ввод шага')            else writeln('   Ввод шага');
    if cur = 3 then writeln('-> Информация о функции') else writeln('   Информация о функции');
    if cur = 4 then writeln('-> Расчёт Симпсона')      else writeln('   Расчёт Симпсона');
    if cur = 5 then writeln('-> Точный расчёт')        else writeln('   Точный расчёт');
    if cur = 6 then writeln('-> Погрешности')          else writeln('   Погрешности');
    if cur = 7 then writeln('-> Выход')                else writeln('   Выход');

    writeln;
    writeln('<<<<<< ТЕКУЩИЕ ПАРАМЕТРЫ >>>>>>');

    if limitsOk then
      writeln('Границы: [', a:0:2, '; ', b:0:2, ']')
    else
      writeln('Границы: не заданы');

    if stepOk then
      writeln('Шаг: ', step:0:4)
    else
      writeln('Шаг: не задан');

    k := ReadKey;

    if k = #0 then
    begin
      k := ReadKey;

      if k = #72 then cur := cur - 1;
      if k = #80 then cur := cur + 1;
      if cur < 1 then cur := 7;
      if cur > 7 then cur := 1;

      k := 'x';
    end;

    if (k = #10) or (k = ' ') then
      k := #13;

    if (k = #13) and (cur <> 7) then
    begin
      ClrScr;

      case cur of
        1:
          begin
            limitsOk := ReadNumber('Левая граница: ', a) and
                        ReadNumber('Правая граница: ', b);

            if limitsOk and (a < root) then
            begin
              a := root;
              writeln('Левая граница заменена на корень: ', a:0:6);
            end;

            if limitsOk and (b <= a) then
            begin
              limitsOk := false;
              writeln('Правая должна быть больше левой');
            end;

            sOk := false;
            exactOk := false;
          end;

        2:
          begin
            stepOk := ReadNumber('Шаг: ', step) and (step > 0);

            if not stepOk then
              writeln('Шаг должен быть больше 0');

            sOk := false;
          end;

        3:
          begin
            writeln('Функция: y = 2x^3 - x^2 + x + 15');
            writeln('Корень: ', root:0:6);
            writeln('Метод: Симпсона');
            writeln('Первообразная: x^4/2 - x^3/3 + x^2/2 + 15x');
          end;

        4:
          if not (limitsOk and stepOk) then
            writeln('Сначала введите границы и шаг')
          else if (b - a) / step > 10000 then
            writeln('Шаг слишком маленький')
          else
          begin
            n := trunc((b - a) / step);

            if n mod 2 <> 0 then
              n := n + 1;

            if n < 2 then
              n := 2;

            h := (b - a) / n;
            s := Y(a) + Y(b);

            for i := 1 to n - 1 do
              if i mod 2 <> 0 then
                s := s + Y(a + i*h) * 4
              else
                s := s + Y(a + i*h) * 2;

            s := s * h / 3;
            sOk := true;
            writeln('Итог: ', s:0:6);
          end;

        5:
          if not limitsOk then
            writeln('Сначала введите границы')
          else
          begin
            exact := Primitive(b) - Primitive(a);
            exactOk := true;
            writeln('Точный ответ: ', exact:0:6);
          end;

        6:
          if not (sOk and exactOk) then
            writeln('Сначала выполните оба расчёта')
          else
          begin
            err := exact - s;

            if err < 0 then
              err := -err;

            writeln('Абсолютная погрешность: ', err:0:6);

            if exact <> 0 then
            begin
              rel := err / exact * 100;

              if rel < 0 then
                rel := -rel;

              writeln('Относительная погрешность: ', rel:0:6, '%');
            end
            else
              writeln('Относительную посчитать нельзя');
          end;
      end;

      writeln;
      writeln('Нажмите Enter');
      readln;
    end;
  until (k = #13) and (cur = 7);
end.