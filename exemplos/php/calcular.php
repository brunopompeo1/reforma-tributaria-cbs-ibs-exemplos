<?php
// Calcula CBS/IBS (LC 214/2025) para NFS-e. PHP 7.4+ com extensão curl.
// Sem chave: teste grátis (3 chamadas por IP por dia).
// Com chave: BAI_API_KEY=bai_cr_... php calcular.php  (planos: https://credits.brunopompeo.com.br/empresas)

function calcularCbsIbs(int $ano, string $setor, float $valorServico): array
{
    $headers = ['Content-Type: application/json'];
    $chave = getenv('BAI_API_KEY');
    $headers[] = $chave ? "X-API-Key: $chave" : 'X-Free-Trial: 1';

    $ch = curl_init('https://danfse.brunopompeo.com.br/calculate');
    curl_setopt_array($ch, [
        CURLOPT_POST => true,
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_POSTFIELDS => json_encode(['ano' => $ano, 'setor' => $setor, 'valorServico' => $valorServico]),
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 20,
    ]);
    $resposta = curl_exec($ch);
    if ($resposta === false) {
        throw new RuntimeException('Falha de rede: ' . curl_error($ch));
    }
    $status = curl_getinfo($ch, CURLINFO_HTTP_CODE);

    if ($status === 402) {
        throw new RuntimeException('Teste grátis esgotado hoje. Chave: https://credits.brunopompeo.com.br/empresas');
    }
    $data = json_decode($resposta, true);
    if ($status !== 200 || empty($data['success'])) {
        throw new RuntimeException("Erro $status: " . substr($resposta, 0, 300));
    }
    return $data['rtcCalculation']['rtc'];
}

$rtc = calcularCbsIbs(2027, 'saude', 10000);
$c = $rtc['classification'];
echo "CST: {$c['cst']} | cClassTrib: {$c['cClassTrib']} | {$c['fundamentacaoLegal']}\n";
echo "CBS: {$rtc['cbs']['aliquota']}% = R$ {$rtc['cbs']['valor']}\n";
echo "IBS: {$rtc['ibs']['aliquota']}% = R$ {$rtc['ibs']['valor']}\n";
echo "Total CBS+IBS: R$ {$rtc['totalImpostosRtc']}\n";
echo 'Grupo gIBSCBS: ' . json_encode($rtc['ibscbsOfficialGroup'], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE) . "\n";
