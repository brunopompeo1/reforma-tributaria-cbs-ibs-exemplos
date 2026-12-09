// Calcula CBS/IBS (LC 214/2025) para NFS-e. .NET 6+ (só System.Net.Http e System.Text.Json).
// Rode: dotnet run
// Sem chave: teste grátis (3 chamadas por IP por dia).
// Com chave: defina BAI_API_KEY=bai_cr_...  (planos: https://credits.brunopompeo.com.br/empresas)
using System.Net;
using System.Text;
using System.Text.Json;

using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(20) };

var req = new HttpRequestMessage(HttpMethod.Post, "https://danfse.brunopompeo.com.br/calculate")
{
    Content = new StringContent(
        JsonSerializer.Serialize(new { ano = 2027, setor = "saude", valorServico = 10000 }),
        Encoding.UTF8, "application/json")
};
var chave = Environment.GetEnvironmentVariable("BAI_API_KEY");
if (!string.IsNullOrEmpty(chave)) req.Headers.Add("X-API-Key", chave);
else req.Headers.Add("X-Free-Trial", "1");

var res = await http.SendAsync(req);
var corpo = await res.Content.ReadAsStringAsync();

if (res.StatusCode == HttpStatusCode.PaymentRequired)
{
    Console.WriteLine("Teste grátis esgotado hoje. Chave: https://credits.brunopompeo.com.br/empresas");
    return 1;
}
if (!res.IsSuccessStatusCode)
{
    Console.WriteLine($"Erro {(int)res.StatusCode}: {corpo[..Math.Min(300, corpo.Length)]}");
    return 1;
}

using var doc = JsonDocument.Parse(corpo);
var rtc = doc.RootElement.GetProperty("rtcCalculation").GetProperty("rtc");
var c = rtc.GetProperty("classification");
Console.WriteLine($"CST: {c.GetProperty("cst")} | cClassTrib: {c.GetProperty("cClassTrib")} | {c.GetProperty("fundamentacaoLegal")}");
Console.WriteLine($"CBS: {rtc.GetProperty("cbs").GetProperty("aliquota")}% = R$ {rtc.GetProperty("cbs").GetProperty("valor")}");
Console.WriteLine($"IBS: {rtc.GetProperty("ibs").GetProperty("aliquota")}% = R$ {rtc.GetProperty("ibs").GetProperty("valor")}");
Console.WriteLine($"Total CBS+IBS: R$ {rtc.GetProperty("totalImpostosRtc")}");
Console.WriteLine("Grupo gIBSCBS: " + rtc.GetProperty("ibscbsOfficialGroup").GetRawText());
return 0;
