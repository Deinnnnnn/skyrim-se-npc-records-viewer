unit ExportMechanics;

var
  Lines: TStringList;
  RecordCount: integer;

function CleanText(Value: string): string;
begin
  Result := StringReplace(Value, #9, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
end;

procedure ExportElement(Element: IInterface; ElementPath: string);
var
  Index: integer;
  Child: IInterface;
begin
  if ElementCount(Element) = 0 then begin
    Lines.Add(CleanText(ElementPath) + #9 + CleanText(GetEditValue(Element)));
    Exit;
  end;
  for Index := 0 to ElementCount(Element) - 1 do begin
    Child := ElementByIndex(Element, Index);
    ExportElement(Child, ElementPath + '/' + IntToStr(Index) + ':' + Name(Child));
  end;
end;

function Initialize: integer;
begin
  Lines := TStringList.Create;
  Lines.Add('@MECHANICS' + #9 + '1');
  RecordCount := 0;
  Result := 0;
end;

function Process(RecordElement: IInterface): integer;
begin
  Result := 0;
  if (Signature(RecordElement) <> 'NPC_') and (Signature(RecordElement) <> 'SPEL')
    and (Signature(RecordElement) <> 'CSTY') and (Signature(RecordElement) <> 'PERK') and (Signature(RecordElement) <> 'AVIF')
    and (Signature(RecordElement) <> 'IDLE') then
    Exit;
  Lines.Add('@RECORD' + #9 + GetFileName(GetFile(RecordElement)) + #9 +
    Signature(RecordElement) + #9 + IntToHex(FixedFormID(RecordElement), 8) + #9 +
    CleanText(EditorID(RecordElement)));
  if IsWinningOverride(RecordElement) then
    Lines.Add('/@WinningOverride' + #9 + '1')
  else
    Lines.Add('/@WinningOverride' + #9 + '0');
  ExportElement(RecordElement, '');
  RecordCount := RecordCount + 1;
end;

function Finalize: integer;
var
  OutputPath, PendingDir, NewPath, PreviousPath: string;
  HadPrevious: boolean;
begin
  Result := 1;
  try
    OutputPath := ProgramPath + 'mechanics-export.txt';
    PendingDir := OutputPath + '.pending';
    NewPath := PendingDir + '\new.txt';
    PreviousPath := PendingDir + '\previous.txt';
    if not CreateDir(PendingDir) then begin
      AddMessage('Mechanics export failed: could not create ' + PendingDir);
      Exit;
    end;
    try
      Lines.Add('@END' + #9 + IntToStr(RecordCount));
      Lines.SaveToFile(NewPath);
      HadPrevious := FileExists(OutputPath);
      if HadPrevious and not RenameFile(OutputPath, PreviousPath) then begin
        AddMessage('Mechanics export failed: could not move the previous export.');
        Exit;
      end;
      if not RenameFile(NewPath, OutputPath) then begin
        AddMessage('Mechanics export failed: could not publish ' + OutputPath);
        if HadPrevious and not RenameFile(PreviousPath, OutputPath) then
          AddMessage('Previous export preserved at ' + PreviousPath);
        Exit;
      end;
      if HadPrevious and not DeleteFile(PreviousPath) then
        AddMessage('Previous export could not be removed: ' + PreviousPath);
      Result := 0;
      AddMessage('Mechanics export complete: ' + IntToStr(RecordCount) + ' records. ' + OutputPath);
    finally
      if FileExists(NewPath) then DeleteFile(NewPath);
      if not RemoveDir(PendingDir) then
        AddMessage('Check pending directory before running again: ' + PendingDir);
    end;
  finally
    Lines.Free;
  end;
end;

end.
