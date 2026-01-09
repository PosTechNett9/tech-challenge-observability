# Script para Gerar Traces e Testar Jaeger

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  GERANDO TRACES PARA JAEGER" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se serviços estão rodando
Write-Host "[1/4] Verificando se serviços estão rodando..." -ForegroundColor Yellow

try {
    $users = Invoke-WebRequest -Uri "http://localhost:5117/api/users/1" -TimeoutSec 3 -UseBasicParsing -ErrorAction SilentlyContinue
    Write-Host "✓ Users Service está rodando (porta 5117)" -ForegroundColor Green
} catch {
    Write-Host "✗ Users Service NÃO está rodando!" -ForegroundColor Red
    Write-Host "  Execute: cd tech-challenge-users; dotnet run" -ForegroundColor Gray
    exit 1
}

try {
    $payments = Invoke-WebRequest -Uri "http://localhost:5002/api/payments/user/1" -TimeoutSec 3 -UseBasicParsing -ErrorAction SilentlyContinue
    Write-Host "✓ Payments Service está rodando (porta 5002)" -ForegroundColor Green
} catch {
    Write-Host "✗ Payments Service NÃO está rodando!" -ForegroundColor Red
    Write-Host "  Execute: cd tech-challenge-payments; dotnet run" -ForegroundColor Gray
    exit 1
}

Write-Host ""

# Fazer requisições
Write-Host "[2/4] Fazendo requisições para gerar traces..." -ForegroundColor Yellow
Write-Host ""

for ($i = 1; $i -le 5; $i++) {
    Write-Host "  Requisição $i/5..." -ForegroundColor Gray
    
    # Users
    curl -s http://localhost:5117/api/users/$i | Out-Null
    
    # Payments (gera trace distribuído)
    curl -s -X POST http://localhost:5002/api/payments `
      -H "Content-Type: application/json" `
      -d "{`"userId`": $i, `"amount`": 99.90, `"paymentMethod`": `"credit_card`"}" | Out-Null
    
    Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "✓ 5 requisições completas!" -ForegroundColor Green
Write-Host ""

# Aguardar
Write-Host "[3/4] Aguardando traces chegarem no Jaeger..." -ForegroundColor Yellow
for ($i = 15; $i -gt 0; $i--) {
    Write-Host "  $i segundos restantes..." -ForegroundColor Gray
    Start-Sleep -Seconds 1
}
Write-Host ""

# Instruções finais
Write-Host "[4/4] Verificar no Jaeger:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Acesse: http://localhost:16686" -ForegroundColor Cyan
Write-Host "2. Atualize a página (F5)" -ForegroundColor White
Write-Host "3. Clique no dropdown 'Service'" -ForegroundColor White
Write-Host "4. Você DEVE ver:" -ForegroundColor White
Write-Host "   - users-service" -ForegroundColor Green
Write-Host "   - payments-service" -ForegroundColor Green
Write-Host ""
Write-Host "5. Selecione 'payments-service'" -ForegroundColor White
Write-Host "6. Clique em 'Find Traces'" -ForegroundColor White
Write-Host "7. Clique em um trace para ver os detalhes!" -ForegroundColor White
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SE NÃO APARECER:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. REINICIE os serviços (Ctrl+C e dotnet run novamente)" -ForegroundColor Yellow
Write-Host "2. Execute este script novamente" -ForegroundColor Yellow
Write-Host "3. Confira o Program.cs (deve ter OpenTelemetry configurado)" -ForegroundColor Yellow
Write-Host ""

# Abrir Jaeger automaticamente
Start-Process "http://localhost:16686"