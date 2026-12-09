#!/usr/bin/env bash
# Calcula CBS/IBS (LC 214/2025) de uma NFS-e e devolve CST, cClassTrib e o grupo gIBSCBS.
# Sem chave: usa o teste grátis (3 chamadas por IP por dia).
# Com chave: export BAI_API_KEY=bai_cr_...  (planos em https://credits.brunopompeo.com.br/empresas)
set -euo pipefail

URL="https://danfse.brunopompeo.com.br/calculate"
BODY='{"ano":2027,"setor":"saude","valorServico":10000}'

if [ -n "${BAI_API_KEY:-}" ]; then
  AUTH=(-H "X-API-Key: ${BAI_API_KEY}")
else
  AUTH=(-H "X-Free-Trial: 1")
fi

curl -sS -X POST "$URL" \
  -H "content-type: application/json" \
  "${AUTH[@]}" \
  -d "$BODY"
echo
