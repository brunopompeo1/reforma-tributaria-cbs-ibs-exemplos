program CalculoCbsIbs;

{ Calcula CBS/IBS (LC 214/2025) para NFS-e chamando uma API REST.
  Delphi 10.3 Rio ou superior (System.Net.HttpClient + System.JSON).
  Sem chave: teste grátis (3 chamadas por IP por dia).
  Com chave: defina a variável de ambiente BAI_API_KEY=bai_cr_...
  Planos: https://credits.brunopompeo.com.br/empresas }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.JSON, System.Net.HttpClient, System.Net.URLClient;

const
  URL_API = 'https://danfse.brunopompeo.com.br/calculate';

var
  Http: THTTPClient;
  Corpo: TStringStream;
  Resp: IHTTPResponse;
  Json, Rtc, Classif: TJSONObject;
  Chave: string;
  Headers: TNetHeaders;
begin
  Http := THTTPClient.Create;
  Corpo := TStringStream.Create('{"ano":2027,"setor":"saude","valorServico":10000}', TEncoding.UTF8);
  try
    try
      Chave := GetEnvironmentVariable('BAI_API_KEY');
      if Chave <> '' then
        Headers := [TNetHeader.Create('X-API-Key', Chave)]
      else
        Headers := [TNetHeader.Create('X-Free-Trial', '1')];
      Http.ContentType := 'application/json';
      Http.ConnectionTimeout := 20000;
      Http.ResponseTimeout := 20000;

      Resp := Http.Post(URL_API, Corpo, nil, Headers);

      if Resp.StatusCode = 402 then
      begin
        Writeln('Teste grátis esgotado hoje. Chave: https://credits.brunopompeo.com.br/empresas');
        ExitCode := 1;
        Exit;
      end;
      if Resp.StatusCode <> 200 then
      begin
        Writeln('Erro ', Resp.StatusCode, ': ', Copy(Resp.ContentAsString(TEncoding.UTF8), 1, 300));
        ExitCode := 1;
        Exit;
      end;

      Json := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8)) as TJSONObject;
      try
        Rtc := (Json.GetValue('rtcCalculation') as TJSONObject).GetValue('rtc') as TJSONObject;
        Classif := Rtc.GetValue('classification') as TJSONObject;
        Writeln('CST: ', Classif.GetValue<string>('cst'), ' | cClassTrib: ', Classif.GetValue<string>('cClassTrib'));
        Writeln('Fundamento: ', Classif.GetValue<string>('fundamentacaoLegal'));
        Writeln('CBS: R$ ', (Rtc.GetValue('cbs') as TJSONObject).GetValue<Double>('valor'):0:2);
        Writeln('IBS: R$ ', (Rtc.GetValue('ibs') as TJSONObject).GetValue<Double>('valor'):0:2);
        Writeln('Total CBS+IBS: R$ ', Rtc.GetValue<Double>('totalImpostosRtc'):0:2);
        Writeln('Grupo gIBSCBS: ', Rtc.GetValue('ibscbsOfficialGroup').ToJSON);
      finally
        Json.Free;
      end;
    except
      on E: Exception do
      begin
        Writeln('Falha: ', E.Message);
        ExitCode := 1;
      end;
    end;
  finally
    Corpo.Free;
    Http.Free;
  end;
end.
