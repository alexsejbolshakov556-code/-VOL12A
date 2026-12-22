unit History;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses SysUtils,Classes,Core;
function Process(Action,A,Op,B,Idx:string):string;
implementation
const FileName='history.txt';
procedure ValidateLine(const S:string);
var Parts:TStringList; Expected:string;
begin
 Parts:=TStringList.Create;
 try
  Parts.StrictDelimiter:=True;
  Parts.Delimiter:=' ';
  Parts.DelimitedText:=S;
  if (Length(S)>100) or (Parts.Count<>5) then
   raise Exception.Create('Повреждена история. Проверьте history.txt');
  try
   Expected:=Expression(Parts[0],Parts[1],Parts[2]);
   if Expected<>S then raise Exception.Create('Неверная строка');
  except
   on E:Exception do raise Exception.Create('Повреждена история. Проверьте history.txt');
  end;
 finally Parts.Free; end;
end;
function Process(Action,A,Op,B,Idx:string):string;
var L:TStringList;I:integer;
begin
 L:=TStringList.Create;
 try
  { Restore the previous version if a Windows save was interrupted. }
  if not FileExists(FileName) and FileExists(FileName+'.bak') then
   if not RenameFile(FileName+'.bak',FileName) then
    raise Exception.Create('Не удалось восстановить историю');
  if FileExists(FileName) then L.LoadFromFile(FileName);
  if L.Count>200 then raise Exception.Create('Повреждена история. Слишком много записей');
  for I:=0 to L.Count-1 do ValidateLine(L[I]);
  if Action<>'list' then begin
   if Action='add' then L.Insert(0,Expression(A,Op,B))
   else begin
    I:=StrToIntDef(Idx,-1);
    if (I<0) or (I>=L.Count) then raise Exception.Create('Запись не найдена');
    if Action='delete' then L.Delete(I)
    else if Action='edit' then L[I]:=Expression(A,Op,B)
    else raise Exception.Create('Неизвестная команда');
   end;
   if L.Count>200 then L.Delete(L.Count-1);
   L.SaveToFile(FileName+'.tmp');
   {$ifdef windows}
   if FileExists(FileName+'.bak') and not DeleteFile(FileName+'.bak') then
    raise Exception.Create('Не удалось удалить старую копию истории');
   if FileExists(FileName) and not RenameFile(FileName,FileName+'.bak') then
    raise Exception.Create('Не удалось создать копию истории');
   {$endif}
   if not RenameFile(FileName+'.tmp',FileName) then begin
    if not FileExists(FileName) then RenameFile(FileName+'.bak',FileName);
    raise Exception.Create('Не удалось сохранить историю');
   end;
   DeleteFile(FileName+'.bak');
  end;
  Result:=L.Text;
 finally L.Free; end;
end;
end.
