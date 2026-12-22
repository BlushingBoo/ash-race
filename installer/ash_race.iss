; Inno Setup 6 script for Ash Race (unofficial multiplayer descent mod for Idols of Ash 1.41)
#define MyAppName "Ash Race"
#ifndef MyAppVersion
#define MyAppVersion "1.0.0"
#endif
#define MyAppPublisher "Ash Race Mod"
#define RepoRoot ".."

[Setup]
AppId={{7A9B4C2E-6F1D-4E83-A52C-91F30E8B42D1}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={code:GetDefaultGameDir}
DisableProgramGroupPage=yes
OutputDir={#RepoRoot}\dist
OutputBaseFilename=AshRace-v{#MyAppVersion}-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DirExistsWarning=no
AppendDefaultDirName=no
UninstallDisplayName={#MyAppName} v{#MyAppVersion} (Idols of Ash mod)

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
SelectDirLabel3=Setup will install {#MyAppName} for Idols of Ash. Select your Idols of Ash game folder (the folder containing idols_of_ash.exe).
SelectDirBrowseLabel=To continue, click Next. If Idols of Ash is installed in a different folder, click Browse.

[Files]
Source: "{#RepoRoot}\ash_race\*.gd"; DestDir: "{userappdata}\Godot\app_userdata\Idols of Ash\ash_race"; Flags: ignoreversion
Source: "{#RepoRoot}\override.cfg"; DestDir: "{app}"; DestName: "override.cfg"; Flags: ignoreversion onlyifdoesntexist uninsneveruninstall

[Code]
const
  AUTOLOAD_ENTRY = 'AshRace="*user://ash_race/race_loader.gd"';

function FindInSteamLibrary(const SteamRoot: string): string;
var
  Cand, VdfPath, VdfContent, Line, LibPath: string;
  RawVdf: AnsiString;
  P, Q1, Q2: Integer;
begin
  Result := '';
  Cand := AddBackslash(SteamRoot) + 'steamapps\common\IdolsOfAsh';
  if FileExists(Cand + '\idols_of_ash.exe') then
  begin
    Result := Cand;
    Exit;
  end;

  VdfPath := AddBackslash(SteamRoot) + 'steamapps\libraryfolders.vdf';
  if not FileExists(VdfPath) then
    Exit;

  if not LoadStringFromFile(VdfPath, RawVdf) then
    Exit;
  VdfContent := string(RawVdf);

  while Length(VdfContent) > 0 do
  begin
    P := Pos('"path"', VdfContent);
    if P = 0 then
      Break;
    Delete(VdfContent, 1, P + 5);
    Q1 := Pos('"', VdfContent);
    if Q1 = 0 then
      Break;
    Delete(VdfContent, 1, Q1);
    Q2 := Pos('"', VdfContent);
    if Q2 = 0 then
      Break;
    Line := Copy(VdfContent, 1, Q2 - 1);
    Delete(VdfContent, 1, Q2);
    StringChangeEx(Line, '\\', '\', True);
    LibPath := AddBackslash(Line) + 'steamapps\common\IdolsOfAsh';
    if FileExists(LibPath + '\idols_of_ash.exe') then
    begin
      Result := LibPath;
      Exit;
    end;
  end;
end;

function GetDefaultGameDir(Param: string): string;
var
  SteamPath, Found: string;
begin
  if RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', SteamPath) then
  begin
    StringChangeEx(SteamPath, '/', '\', True);
    Found := FindInSteamLibrary(SteamPath);
    if Found <> '' then
    begin
      Result := Found;
      Exit;
    end;
  end;

  if RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Valve\Steam', 'InstallPath', SteamPath) then
  begin
    Found := FindInSteamLibrary(SteamPath);
    if Found <> '' then
    begin
      Result := Found;
      Exit;
    end;
  end;

  Result := ExpandConstant('{pf32}\Steam\steamapps\common\IdolsOfAsh');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    if not FileExists(AddBackslash(WizardDirValue) + 'idols_of_ash.exe') then
    begin
      MsgBox(
        'idols_of_ash.exe was not found in:' + #13#10 +
        WizardDirValue + #13#10#13#10 +
        'Please select the folder where Idols of Ash is installed.',
        mbError, MB_OK
      );
      Result := False;
    end;
  end;
end;

procedure EnsureOverrideCfg(const GameDir: string);
var
  CfgPath, Content, LowerContent: string;
  RawCfg: AnsiString;
  Idx: Integer;
begin
  CfgPath := AddBackslash(GameDir) + 'override.cfg';
  if not FileExists(CfgPath) then
    Exit;

  if not LoadStringFromFile(CfgPath, RawCfg) then
    Exit;
  Content := string(RawCfg);

  LowerContent := Lowercase(Content);
  if Pos('ashrace=', LowerContent) > 0 then
  begin
    StringChangeEx(Content, 'AshRace="*user://ash_race/race_main.gd"', AUTOLOAD_ENTRY, True);
    SaveStringToFile(CfgPath, AnsiString(Content), False);
    Exit;
  end;

  Idx := Pos('[autoload]', LowerContent);
  if Idx > 0 then
  begin
    Idx := Idx + Length('[autoload]');
    while (Idx <= Length(Content)) and (Content[Idx] <> #10) do
      Idx := Idx + 1;
    if Idx <= Length(Content) then
      Insert(AUTOLOAD_ENTRY + #13#10, Content, Idx + 1)
    else
      Content := Content + #13#10 + AUTOLOAD_ENTRY + #13#10;
  end
  else
  begin
    if (Length(Content) > 0) and (Content[Length(Content)] <> #10) then
      Content := Content + #13#10;
    Content := Content + #13#10 + '[autoload]' + #13#10 + AUTOLOAD_ENTRY + #13#10;
  end;

  SaveStringToFile(CfgPath, AnsiString(Content), False);
end;

procedure RemoveAshRaceFromOverrideCfg(const GameDir: string);
var
  CfgPath, Content, Line, NewContent, Trimmed: string;
  RawCfg: AnsiString;
  P: Integer;
  HasOtherSettings: Boolean;
begin
  CfgPath := AddBackslash(GameDir) + 'override.cfg';
  if not FileExists(CfgPath) then
    Exit;

  if not LoadStringFromFile(CfgPath, RawCfg) then
    Exit;
  Content := string(RawCfg);

  NewContent := '';
  HasOtherSettings := False;
  while Length(Content) > 0 do
  begin
    P := Pos(#10, Content);
    if P > 0 then
    begin
      Line := Copy(Content, 1, P - 1);
      Delete(Content, 1, P);
    end
    else
    begin
      Line := Content;
      Content := '';
    end;

    Trimmed := Trim(Line);
    if Pos('ashrace=', Lowercase(Trimmed)) = 1 then
      Continue;

    if (Trimmed <> '') and (Trimmed[1] <> ';') and (Lowercase(Trimmed) <> '[autoload]') then
      HasOtherSettings := True;

    NewContent := NewContent + Line + #10;
  end;

  if HasOtherSettings then
    SaveStringToFile(CfgPath, AnsiString(NewContent), False)
  else
    DeleteFile(CfgPath);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    EnsureOverrideCfg(ExpandConstant('{app}'));
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
  begin
    RemoveAshRaceFromOverrideCfg(ExpandConstant('{app}'));
    RemoveDir(ExpandConstant('{userappdata}\Godot\app_userdata\Idols of Ash\ash_race'));
  end;
end;
