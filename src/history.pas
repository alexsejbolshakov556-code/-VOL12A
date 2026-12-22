unit History;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses SysUtils,Classes,Core;
function Process(Action,A,Op,B,Idx:string):string;
implementation
const FileName='history.txt';
function Process(Action,A,Op,B,Idx:string):string;
var L:TStringList;I:integer;S:string;
begin
 L:=TStringList.Create;
 try
  if FileExists(FileName) then L.LoadFromFile(FileName);
  for I:=0 to L.Count-1 do begin
   S:=L[I];
   if (Pos(' = ',S)=0) or (Length(S)>100) then raise Exception.Create('Повреждена история. Проверьте history.txt');
  end;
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
   if FileExists(FileName) and not RenameFile(FileName,FileName+'.bak') then raise Exception.Create('Не удалось создать копию истории');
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
