// Node 18+ (fetch nativo). Rode: node calcular.mjs
// Sem chave: teste grátis (3 chamadas/IP/dia). Com chave: BAI_API_KEY=bai_cr_... node calcular.mjs
const URL = "https://danfse.brunopompeo.com.br/calculate";

export async function calcularCbsIbs({ ano, setor, valorServico }) {
  const headers = { "content-type": "application/json" };
  if (process.env.BAI_API_KEY) headers["X-API-Key"] = process.env.BAI_API_KEY;
  else headers["X-Free-Trial"] = "1";

  const res = await fetch(URL, { method: "POST", headers, body: JSON.stringify({ ano, setor, valorServico }) });
  const data = await res.json();
  if (res.status === 402) {
    throw new Error("Teste grátis esgotado hoje. Use uma chave: https://credits.brunopompeo.com.br/empresas");
  }
  if (!res.ok || !data.success) throw new Error(`Erro ${res.status}: ${JSON.stringify(data).slice(0, 300)}`);
  return data.rtcCalculation.rtc;
}

const rtc = await calcularCbsIbs({ ano: 2027, setor: "saude", valorServico: 10000 });
console.log("CST:", rtc.classification.cst, "| cClassTrib:", rtc.classification.cClassTrib);
console.log("Fundamento:", rtc.classification.fundamentacaoLegal);
console.log("CBS:", rtc.cbs.aliquota + "%", "R$", rtc.cbs.valor);
console.log("IBS:", rtc.ibs.aliquota + "%", "R$", rtc.ibs.valor);
console.log("Total CBS+IBS: R$", rtc.totalImpostosRtc);
console.log("Grupo gIBSCBS para o XML:", JSON.stringify(rtc.ibscbsOfficialGroup, null, 2));
