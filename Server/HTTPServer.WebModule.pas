unit HTTPServer.WebModule;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  Web.HTTPApp;

type
  THttpWebModule = class(TWebModule)
    procedure WebModuleDefaultHandlerAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure HttpWebModuleUserAction(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure WebModuleBeforeDispatch(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
  end;

var
  WebModuleClass: TComponentClass = THttpWebModule;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

uses
  HTTPServer.Repository;

procedure THttpWebModule.HttpWebModuleUserAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  UserIdStr: string;
  UserId: Integer;
  JsonResult: string;
begin
  Response.ContentType := 'application/json;charset=UTF-8';

  // Extract the UserId
  UserIdStr :=  TPath.GetFileName(Request.PathInfo);
  if UserIdStr.IsEmpty or (UserIdStr.ToLower = '/user') then
  begin
    // No ID was passed, returns the complete list of users.
    JsonResult := TUserRepository.GetUsers;
  end
  else
  begin
    // An ID was passed; try converting it to an integer.
    if TryStrToInt(UserIdStr, UserId) then
    begin
      // Get the user from the user repository
      JsonResult := TUserRepository.GetUserById(UserId);
      if JsonResult.IsEmpty then
      begin
        // ID not found - 404 error "Not Found"
        Response.StatusCode := 404;
        JsonResult := '{"error": "User not found"}';
      end;
    end
    else
    begin
      // Invalid ID - Bad Request
      Response.StatusCode := 400;
      JsonResult := '{"error": "Invalid user ID"}';
    end;
  end;

  Response.Content := JsonResult;
end;

procedure THttpWebModule.WebModuleBeforeDispatch(Sender: TObject; Request:
  TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  if Request.PathInfo = '/user' then
  begin
    Response.SendRedirect('/user/');
  end;
end;

procedure THttpWebModule.WebModuleDefaultHandlerAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  Response.Content :=
    '<html>' +
    '<head><title>CodeRage 2025 - Demo Server</title></head>' +
    '<body><p>Available Endpoints:</p><ul><li>GET /user</li><li>GET  /user/{id}</li></ul></body>' +
    '</html>';
end;

end.
