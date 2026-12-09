# Reforma Tributária: calcular CBS e IBS na NFS-e (exemplos em curl, Node, Python, PHP, C# e Delphi)

[![Exemplos rodando de verdade](https://github.com/brunopompeo1/reforma-tributaria-cbs-ibs-exemplos/actions/workflows/exemplos.yml/badge.svg)](https://github.com/brunopompeo1/reforma-tributaria-cbs-ibs-exemplos/actions/workflows/exemplos.yml)

Exemplos prontos para **calcular CBS e IBS** (LC 214/2025) de uma NFS-e ou NF-e e receber de volta o **CST**, o **cClassTrib** e o **grupo `gIBSCBS`** já montado para o XML. Cada exemplo cabe em um arquivo e roda com o **teste grátis** (3 chamadas por IP por dia, sem cadastro).

> Para quem é: programador de software house, ERP ou emissor de nota que precisa adaptar o sistema à Reforma Tributária sem subir o servidor Java da calculadora oficial.

## Índice

- [Teste em 10 segundos (curl)](#teste-em-10-segundos-curl)
- [O que a API devolve (CST, cClassTrib e gIBSCBS)](#o-que-a-api-devolve-cst-cclasstrib-e-gibscbs)
- [Exemplos por linguagem](#exemplos-por-linguagem)
- [Tabela de setores: cClassTrib, CST e redução de alíquota](#tabela-de-setores-cclasstrib-cst-e-redução-de-alíquota)
- [Alíquotas da transição 2026–2033](#alíquotas-da-transição-20262033)
- [Como preencher cClassTrib e CST](#como-preencher-cclasstrib-e-cst)
- [Planos e preço](#planos-e-preço)
- [Perguntas frequentes](#perguntas-frequentes)

## Teste em 10 segundos (curl)

```bash
curl -X POST https://danfse.brunopompeo.com.br/calculate \
  -H "content-type: application/json" \
  -H "X-Free-Trial: 1" \
  -d '{"ano":2027,"setor":"saude","valorServico":10000}'
```

- `ano`: competência de 2026 a 2033.
- `setor`: um dos setores da [tabela abaixo](#tabela-de-setores-cclasstrib-cst-e-redução-de-alíquota). A lista completa de apelidos aceitos sai em `GET https://danfse.brunopompeo.com.br/tables`.
- `valorServico`: valor do serviço em reais. Também aceita texto no formato brasileiro (`"1.500,50"`).
- Também dá para mandar o `cClassTrib` direto no corpo, em vez do `setor`.

## O que a API devolve (CST, cClassTrib e gIBSCBS)

Resposta real (resumida) para um serviço de saúde de R$ 10.000 em 2027:

```json
{
  "success": true,
  "rtcCalculation": {
    "rtc": {
      "ano": 2027,
      "classification": {
        "cClassTrib": "200029",
        "cst": "200",
        "cstDescricao": "Alíquota reduzida",
        "descricao": "Fornecimento dos serviços de saúde humana (Anexo III)",
        "redCbsPct": 60,
        "redIbsPct": 60,
        "fundamentacaoLegal": "LC 214/2025 — Art. 130 (Anexo 3)"
      },
      "cbs": { "aliquotaNominal": 8.8, "reducaoPct": 60, "aliquota": 3.52, "valor": 352,
               "memoria": "R$ 10000.00 * (8.8% * (1 - 60%)) = R$ 352.00" },
      "ibs": { "aliquotaNominal": 0.1, "reducaoPct": 60, "aliquota": 0.04, "valor": 4,
               "valorUf": 2, "valorMun": 2 },
      "totalImpostosRtc": 356,
      "ibscbsOfficialGroup": {
        "CST": "200",
        "cClassTrib": "200029",
        "gIBSCBS": {
          "vBC": "10000.00",
          "gIBSUF":  { "pIBSUF": "0.0500",  "gRed": { "pRedAliq": "60.00", "pAliqEfet": "0.0200" }, "vIBSUF": "2.00" },
          "gIBSMun": { "pIBSMun": "0.0500", "gRed": { "pRedAliq": "60.00", "pAliqEfet": "0.0200" }, "vIBSMun": "2.00" },
          "vIBS": "4.00",
          "gCBS":    { "pCBS": "8.8000",    "gRed": { "pRedAliq": "60.00", "pAliqEfet": "3.5200" }, "vCBS": "352.00" }
        }
      }
    }
  }
}
```

O bloco `ibscbsOfficialGroup` usa os nomes de tag do leiaute da NFS-e/NF-e (`gIBSCBS`, `gIBSUF`, `gIBSMun`, `gCBS`, `gRed`, `pRedAliq`, `pAliqEfet`). Dá para serializar direto no seu XML. Cada valor vem com a `memoria` do cálculo, para mostrar ao contador.

## Exemplos por linguagem

Todos seguem a mesma regra: **sem chave** usam o teste grátis; **com a variável de ambiente `BAI_API_KEY`** usam a sua chave do plano. Todos tratam o caso de teste grátis esgotado (HTTP 402).

| Linguagem | Arquivo | Requisitos | Como rodar |
|---|---|---|---|
| curl / bash | [`exemplos/curl/calcular.sh`](exemplos/curl/calcular.sh) | curl | `bash calcular.sh` |
| Node.js | [`exemplos/node/calcular.mjs`](exemplos/node/calcular.mjs) | Node 18+ (fetch nativo, zero dependências) | `node calcular.mjs` |
| Python | [`exemplos/python/calcular.py`](exemplos/python/calcular.py) | Python 3.8+ (só biblioteca padrão) | `python calcular.py` |
| PHP | [`exemplos/php/calcular.php`](exemplos/php/calcular.php) | PHP 7.4+ com extensão curl | `php calcular.php` |
| C# / .NET | [`exemplos/csharp/Program.cs`](exemplos/csharp/Program.cs) | .NET 8+ (HttpClient + System.Text.Json) | `dotnet run` |
| Delphi | [`exemplos/delphi/CalculoCbsIbs.dpr`](exemplos/delphi/CalculoCbsIbs.dpr) | Delphi 10.3 Rio+ (System.Net.HttpClient + System.JSON) | abrir e compilar como aplicação console |

Saída esperada (Node, Python, PHP e C# imprimem o mesmo):

```
CST: 200 | cClassTrib: 200029 | LC 214/2025 — Art. 130 (Anexo 3)
CBS: 3.52% = R$ 352
IBS: 0.04% = R$ 4
Total CBS+IBS: R$ 356
Grupo gIBSCBS: { ... }
```

**PHP no Windows:** se aparecer `unable to get local issuer certificate`, aponte `curl.cainfo` no `php.ini` para um `cacert.pem` (https://curl.se/ca/cacert.pem). É configuração do PHP, não da API.

## Tabela de setores: cClassTrib, CST e redução de alíquota

Valores de `GET /tables` (base de referência **V0073**, IT 2025.002 v1.71). Confira sempre o texto da lei e a tabela oficial antes de parametrizar produção.

| `setor` | cClassTrib | CST | Redução CBS/IBS | Fundamento citado pela API |
|---|---|---|---|---|
| `padrao` | 000001 | 000 | 0% | LC 214/2025 (tributação integral) |
| `cesta_basica` | 200003 | 200 | 100% (alíquota zero) | Art. 125 (Anexo I) |
| `locacao_imoveis` | 200027 | 200 | 70% | Art. 261, parágrafo único |
| `educacao` | 200028 | 200 | 60% | Art. 129 (Anexo II) |
| `saude` | 200029 | 200 | 60% | Art. 130 (Anexo III) |
| `ciberseguranca` | 200044 | 200 | 60% | Art. 142, II |
| `construcao_civil` | 200046 | 200 | 50% | Art. 261 (bens imóveis) |
| `bares_restaurantes` | 200047 | 200 | 40% | Art. 275 |
| `profissao_intelectual` | 200052 | 200 | 30% | Art. 127 |
| `combustiveis` | 620001 | 620 | monofásico | Art. 172 |

Apelidos aceitos (exemplos): `clinica`, `hospital`, `dentista`, `odontologia`, `psicologia`, `fisioterapia`, `laboratorio` → saúde; `escola`, `faculdade`, `creche`, `universidade` → educação; `construtora`, `incorporadora`, `obra` → construção civil; `advocacia`, `contabilidade`, `engenharia`, `arquitetura` → profissão intelectual; `restaurante`, `lanchonete`, `hotel`, `pousada` → bares e restaurantes / hotelaria. A API **não** dá os 60% da saúde para clínica estética ou veterinária, e avisa quando o setor não é reconhecido.

## Alíquotas da transição 2026–2033

| Ano | CBS | IBS (UF + Mun) | Fase |
|---|---|---|---|
| 2026 | 0,9% | 0,1% | Ano-teste, compensável com PIS/COFINS |
| 2027 | 8,8% | 0,1% (0,05% + 0,05%) | CBS plena, fim de PIS/COFINS |
| 2028 | 8,8% | 0,1% | CBS plena, IBS em teste |
| 2029 | 8,8% | 1,77% | ICMS/ISS reduzidos em 10% |
| 2030 | 8,8% | 3,54% | ICMS/ISS reduzidos em 20% |
| 2031 | 8,8% | 5,31% | ICMS/ISS reduzidos em 30% |
| 2032 | 8,8% | 7,08% | ICMS/ISS reduzidos em 40% |
| 2033 | 8,8% | 17,7% | IVA dual pleno |

As alíquotas de 2027 em diante são **de referência** e podem mudar por resolução do Senado. A API atualiza a tabela quando a Receita publica nova versão; a versão usada vem em `meta.rfbDbVersion` em toda resposta.

## Como preencher cClassTrib e CST

1. **CST-IBS/CBS** (3 dígitos) diz *como* o item é tributado: `000` tributação integral, `200` alíquota reduzida, `410` imunidade/não incidência, `620` monofásico etc.
2. **cClassTrib** (6 dígitos) diz *com base em qual dispositivo da lei*. Os 3 primeiros dígitos do cClassTrib são o próprio CST: `200029` → CST `200`.
3. O cClassTrib define quais campos do grupo `gIBSCBS` são obrigatórios (por exemplo, `gRed` com `pRedAliq` quando há redução).
4. Na NFS-e padrão nacional, os dados vão no grupo `IBSCBS` da DPS; na NF-e, no grupo `UB` de cada item.
5. Erro comum: mandar CST `000` (alíquota cheia) para um serviço que tem direito a redução. O cliente paga imposto a mais e a nota fica errada.

Se o seu sistema já sabe o setor ou o NBS do serviço, a API devolve os dois códigos e os valores numa chamada só.

## Planos e preço

| Opção | Preço | Para quem |
|---|---|---|
| Teste grátis | R$ 0, 3 chamadas por IP por dia | avaliar e desenvolver |
| Créditos avulsos por Pix | a partir de US$ 5 | volume baixo ou eventual: [comprar por Pix](https://credits.brunopompeo.com.br/pix?pack=5) |
| Plano Básico | R$ 197/mês | software house pequena |
| Plano Pro | R$ 497/mês | ERP com base de clientes média |
| Plano Empresa | R$ 997/mês | alto volume |

Os planos mensais têm **7 dias grátis** e cartão: **[ver planos para empresas](https://credits.brunopompeo.com.br/empresas)**. A chave chega por e-mail e vai no cabeçalho `X-API-Key`.

## Perguntas frequentes

**Isso substitui a calculadora oficial da Receita?**
Não. A Receita publicou a [Calculadora de Tributos](https://github.com/ReceitaFederal/calculadora-rtc-regime-regular) com código aberto (MIT), e esta API usa as tabelas dela. A diferença é operacional: aqui não há servidor Java para subir nem atualizar; é uma chamada HTTP servida na borda da Cloudflare, sem infraestrutura do seu lado.

**Os valores são definitivos?**
São calculados pelas regras e tabelas vigentes da LC 214/2025 com as alíquotas de referência publicadas. Confira com o seu contador antes de emitir em produção, como faria com qualquer motor fiscal.

**Funciona em agente de IA?**
Sim. A mesma API existe como servidor MCP (`npx @brunopompeo/brazil-ai-x402-mcp`). Veja [brazil-ai-fiscal-apis-x402](https://github.com/brunopompeo1/brazil-ai-fiscal-apis-x402).

**Como foi testado?**
Os exemplos em curl, Node, Python, PHP e C# rodam contra a API real a cada alteração e toda segunda-feira, numa máquina Linux limpa do GitHub Actions (veja o selo no topo). O de Delphi foi escrito com as units padrão do Delphi 10.3+, mas não compilado neste repositório; se der erro na sua versão, abra uma issue.

---

Mais APIs fiscais brasileiras (auditoria de NF-e, CNPJ, folha, Simples Nacional): [brunopompeo1/brazil-ai-fiscal-apis-x402](https://github.com/brunopompeo1/brazil-ai-fiscal-apis-x402) · Contato: abra uma issue.

Licença MIT.
