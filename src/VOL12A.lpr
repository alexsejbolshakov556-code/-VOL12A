program VOL12A;
{$mode objfpc}{$H+}{$codepage utf8}

uses
  {$ifdef unix}cthreads, cwstring,{$endif}
  {$ifdef windows}Windows, ShellApi,{$endif}
  Classes, SysUtils, fphttpserver, Core, History;

type
  TDashboard = class(TFPHTTPServer)
  private
    BrowserOpened: Boolean;
    procedure Ready(Sender: TObject);
  protected
    procedure HandleRequest(var Req: TFPHTTPConnectionRequest;
      var Res: TFPHTTPConnectionResponse); override;
  public
    procedure Run;
  end;

procedure TDashboard.HandleRequest(var Req: TFPHTTPConnectionRequest;
  var Res: TFPHTTPConnectionResponse);


  procedure SendFile(const Name, Mime: string);
  begin
    Res.ContentType:=Mime;
    Res.ContentStream:=TFileStream.Create(Name,fmOpenRead or fmShareDenyWrite);
    Res.FreeContentStream:=True;
  end;

  procedure Fail(Code: Integer; const MessageText: string);
  begin
    Res.Code:=Code;
    Res.ContentType:='text/plain; charset=utf-8';
    Res.Content:=MessageText;
  end;

begin
  Res.CustomHeaders.Values['Cache-Control']:='no-store';
  Res.CustomHeaders.Values['X-Frame-Options']:='DENY';
  if Req.Host<>'127.0.0.1:'+IntToStr(Port) then
  begin
    Fail(403,'Недопустимый адрес.');
    Exit;
  end;
  try
    if (Req.Method='GET') and ((Req.PathInfo='/') or (Req.PathInfo='')) then SendFile('assets/index.html','text/html; charset=utf-8')
    else if (Req.Method='POST') and (Req.PathInfo='/calc') and (Req.GetCustomHeader('X-Calc')='1') then begin
      Res.ContentType:='text/plain; charset=utf-8';
      with Req.ContentFields do
       Res.Content:=Process(Values['action'],Values['a'],Values['op'],Values['b'],Values['id']);
    end else Fail(404,'Страница не найдена');
  except
    on E:EFOpenError do Fail(400,'Не удалось открыть историю');
    on E:EFCreateError do Fail(400,'Нет прав на запись в папку');
    on E:Exception do Fail(400,E.Message);
  end;
end;

procedure TDashboard.Ready(Sender: TObject);
var URL: string;
begin
  if BrowserOpened then Exit;
  BrowserOpened:=True;
  URL:='http://127.0.0.1:'+IntToStr(Port)+'/';
  Writeln('Калькулятор VOL.12А | ',URL);
  Writeln('Keep this window open. Press Ctrl+C to stop.');
  Flush(Output);
  {$ifdef windows}
  if ParamStr(1)<>'--no-browser' then
    ShellExecuteA(0,'open',PAnsiChar(URL),nil,nil,SW_SHOWNORMAL);
  {$endif}
end;

procedure TDashboard.Run;
begin
  Address:='127.0.0.1';
  Port:=18639;
  Threaded:=False;
  AcceptIdleTimeout:=250;
  OnAcceptIdle:=@Ready;
  Active:=True;
end;

procedure UseAppFolder;
{$ifdef windows}
var Buf: array[0..32767] of WideChar; Folder: UnicodeString;
begin
  SetString(Folder,PWideChar(@Buf[0]),GetModuleFileNameW(0,@Buf[0],Length(Buf)));
  if not SetCurrentDirectoryW(PWideChar(ExtractFilePath(Folder))) then RaiseLastOSError;
end;
{$else}
begin
  SetCurrentDir(ExtractFilePath(ExpandFileName(ParamStr(0))));
end;
{$endif}

var Server: TDashboard;
begin
  SetMultiByteConversionCodePage(CP_UTF8);
  {$ifdef windows}SetConsoleOutputCP(65001);{$endif}
  try
    UseAppFolder;
    Server:=TDashboard.Create(nil);
    try
      Server.Run;
    finally
      Server.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn('Калькулятор VOL.12А: ',E.Message);
      WriteLn('Check files, folder permissions and port 18639. Press Enter.');
      ReadLn;
      Halt(1);
    end;
  end;
end.