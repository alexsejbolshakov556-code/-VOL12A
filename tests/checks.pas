program Checks;
{$mode objfpc}{$H+}
uses SysUtils,Core;
var n:integer;
procedure Check(ok:boolean);
begin
 inc(n);if not ok then begin writeln('FAIL ',n);halt(1) end;
 writeln('OK ',n)
end;
procedure Reject(a,op,b:string);
begin
 try Expression(a,op,b);except on E:Exception do begin Check(true);exit end;end;Check(false)
end;
begin
 Check(ParseNumber('-2,5')=-2.5);
 Check(Calculate(4,3,'+')=7);
 Check(Calculate(4,7,'-')=-3);
 Check(Calculate(-3,6,'*')=-18);
 Check(Calculate(1,4,'/')=0.25);
 Check(Display(1.5)='1,5');
 Check(Expression('2','+','3')='2 + 3 = 5');
 Reject('4','/','0');Reject('','+','1');Reject('1..2','*','2');Reject('12345678901234567','+','0');Reject('a','-','3');
 writeln('PASSED ',n)
end.
