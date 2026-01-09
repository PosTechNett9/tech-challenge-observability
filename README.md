# 🏗️ Infrastructure - Tech Challenge Fase 3

Esta pasta contém a infraestrutura compartilhada por todos os microsserviços.

## 🐳 Serviços

- **Seq** (port 5341): Logs centralizados
- **Jaeger** (port 16686): Rastreamento distribuído
- **SQL Server Users** (port 1433)
- **SQL Server Payments** (port 1435)
- **SQL Server Games** (port 1434)
- **Elasticsearch** (port 9200)
- **LocalStack** (port 4566): AWS local (SQS, Lambda)

## 🚀 Como Usar

### 1. Iniciar todos os serviços
```bash
docker-compose up -d
```

### 2. Verificar se está tudo rodando
```bash
docker ps
```

### 3. Acessar interfaces

- **Seq**: http://localhost:5341
- **Jaeger**: http://localhost:16686

### 4. Parar os serviços
```bash
docker-compose down
```

### 5. Remover volumes (limpar dados)
```bash
docker-compose down -v
```

## 🧪 Testar Observabilidade

### Windows (PowerShell)
```powershell
.\test-observability.ps1
```

### Linux/Mac (Bash)
```bash
chmod +x test-observability.sh
./test-observability.sh
```

## 📊 Monitoramento

### Ver Logs no Seq

1. Acesse http://localhost:5341
2. Filtre por serviço: `ServiceName = 'UsersService'`
3. Busque erros: `@Level = 'Error'`

### Ver Traces no Jaeger

1. Acesse http://localhost:16686
2. Selecione serviço: `payments-service` ou `users-service`
3. Clique em "Find Traces"
