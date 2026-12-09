"""Calcula CBS/IBS (LC 214/2025) para NFS-e. Só biblioteca padrão (Python 3.8+).

Sem chave: teste grátis (3 chamadas por IP por dia).
Com chave: defina BAI_API_KEY=bai_cr_...  (planos em https://credits.brunopompeo.com.br/empresas)
"""
import json
import os
import urllib.error
import urllib.request

URL = "https://danfse.brunopompeo.com.br/calculate"


def calcular_cbs_ibs(ano: int, setor: str, valor_servico: float) -> dict:
    headers = {"content-type": "application/json", "User-Agent": "exemplo-python/1.0"}
    chave = os.environ.get("BAI_API_KEY")
    if chave:
        headers["X-API-Key"] = chave
    else:
        headers["X-Free-Trial"] = "1"
    corpo = json.dumps({"ano": ano, "setor": setor, "valorServico": valor_servico}).encode()
    req = urllib.request.Request(URL, data=corpo, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            data = json.load(resp)
    except urllib.error.HTTPError as e:
        if e.code == 402:
            raise SystemExit("Teste grátis esgotado hoje. Chave: https://credits.brunopompeo.com.br/empresas")
        raise
    return data["rtcCalculation"]["rtc"]


if __name__ == "__main__":
    rtc = calcular_cbs_ibs(2027, "saude", 10000)
    c = rtc["classification"]
    print(f"CST: {c['cst']} | cClassTrib: {c['cClassTrib']} | {c['fundamentacaoLegal']}")
    print(f"CBS: {rtc['cbs']['aliquota']}% = R$ {rtc['cbs']['valor']}")
    print(f"IBS: {rtc['ibs']['aliquota']}% = R$ {rtc['ibs']['valor']}")
    print(f"Total CBS+IBS: R$ {rtc['totalImpostosRtc']}")
    print("Grupo gIBSCBS:", json.dumps(rtc["ibscbsOfficialGroup"], ensure_ascii=False, indent=2))
