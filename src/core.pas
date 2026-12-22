unit Core;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses SysUtils,Math;
function ParseNumber(S:string):Double;
function Calculate(A,B:Double;Op:string):Double;
function Display(X:Double):string;
function Expression(A,Op,B:string):string;
implementation
function ParseNumber(S:string):Double;
var I,Dots,Digits:integer;
begin
 S:=Trim(S);
 if (S='') or (Length(S)>16) then raise Exception.Create('Введите число длиной до 16 знаков');
 S:=StringReplace(S,',','.',[rfReplaceAll]);Dots:=0;Digits:=0;
 for I:=1 to Length(S) do
  case S[I] of
   '0'..'9':Inc(Digits);
   '.':Inc(Dots);
   '-':if I<>1 then raise Exception.Create('Проверьте знак числа');
   else raise Exception.Create('Допустимы только цифры, минус и разделитель');
  end;
 if (Dots>1) or (Digits=0) or not TryStrToFloat(S,Result) then raise Exception.Create('Проверьте запись числа');
end;
function Calculate(A,B:Double;Op:string):Double;
begin
 case Op of
 '+':Result:=A+B;
 '-':Result:=A-B;
 '*':Result:=A*B;
 '/':begin
   if B=0 then raise Exception.Create('На ноль делить нельзя');
   Result:=A/B;
 end;
 else raise Exception.Create('Выберите операцию');
 end;
end;
function Display(X:Double):string;
begin
 if X=0 then Exit('0');
 Result:=StringReplace(FloatToStrF(X,ffGeneral,15,0),'.',',',[]);
end;
function Expression(A,Op,B:string):string;
var X,Y:Double;
begin
 X:=ParseNumber(A);Y:=ParseNumber(B);
 Result:=Trim(A)+' '+Op+' '+Trim(B)+' = '+Display(Calculate(X,Y,Op));
end;
initialization
 DefaultFormatSettings.DecimalSeparator:='.';
end.
