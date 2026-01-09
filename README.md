# 🔍 Implementação de Observabilidade - Tech Challenge Fase 3

## 📋 Índice

- [Sobre este Documento](#sobre-este-documento)
- [O que foi Implementado](#o-que-foi-implementado)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Estrutura da Solução](#estrutura-da-solução)
- [Configurações Realizadas](#configurações-realizadas)
- [Como Executar](#como-executar)
- [Demonstração](#demonstração)
- [Benefícios Alcançados](#benefícios-alcançados)

---

## 📖 Sobre este Documento

Este documento descreve a **implementação de observabilidade** realizada nos microsserviços do Tech Challenge Fase 3, incluindo:
- **Logs Centralizados** com Serilog e Seq
- **Rastreamento Distribuído** com OpenTelemetry e Jaeger

---

## ✅ O que foi Implementado

### 1. Logs Centralizados (Serilog + Seq)

Implementamos um sistema de logs estruturados onde todos os logs dos três microsserviços (Users, Payments e Games) são enviados para um servidor centralizado (Seq).

**Funcionalidades:**
- ✅ Logs de todos os serviços em um único local
- ✅ Busca e filtros avançados
- ✅ Logs estruturados com contexto rico (UserId, TransactionId, etc.)
- ✅ Visualização em tempo real
- ✅ Correlação de eventos via TraceId

### 2. Rastreamento Distribuído (OpenTelemetry + Jaeger)

Implementamos instrumentação de traces que permite visualizar o caminho completo de uma requisição através dos diferentes microsserviços.

**Funcionalidades:**
- ✅ Visualização do fluxo de requisições entre serviços
- ✅ Medição de tempo de cada operação
- ✅ Identificação de gargalos de performance
- ✅ Mapeamento de dependências entre serviços
- ✅ Análise de spans (operações individuais)

---

## 🛠️ Tecnologias Utilizadas

### Logs Centralizados

| Tecnologia | Versão | Função |
|------------|--------|--------|
| Serilog.AspNetCore | Latest | Biblioteca de logging estruturado |
| Serilog.Sinks.Seq | Latest | Envio de logs para o Seq |
| Serilog.Enrichers.Environment | Latest | Enriquecimento de logs (MachineName) |
| Serilog.Enrichers.Thread | Latest | Enriquecimento de logs (ThreadId) |
| Seq | 2024.1 | Servidor de logs (Docker) |

### Rastreamento Distribuído

| Tecnologia | Versão | Função |
|------------|--------|--------|
| OpenTelemetry.Exporter.Jaeger | Latest | Exportação de traces para Jaeger |
| OpenTelemetry.Extensions.Hosting | Latest | Integração com .NET |
| OpenTelemetry.Instrumentation.AspNetCore | Latest | Instrumentação de requisições HTTP |
| OpenTelemetry.Instrumentation.Http | Latest | Instrumentação de chamadas HTTP |
| OpenTelemetry.Instrumentation.SqlClient | Latest | Instrumentação de queries SQL |
| Jaeger | Latest | Servidor de tracing (Docker) |

---

## 📁 Estrutura da Solução

```
tech-challenge-fase3/
│
├── tech-challenge-users/              # Microsserviço 1
│   ├── Program.cs                     # ✨ Configurado com Serilog + OpenTelemetry
│   ├── appsettings.json              # ✨ URLs do Seq e Jaeger
│   └── Controllers/
│       └── UsersController.cs        # ✨ Logs e traces instrumentados
│
├── tech-challenge-payments/           # Microsserviço 2
│   ├── Program.cs                     # ✨ Configurado com Serilog + OpenTelemetry
│   ├── appsettings.json              # ✨ URLs do Seq e Jaeger
│   └── Controllers/
│       └── PaymentsController.cs     # ✨ Logs e traces instrumentados
│
├── tech-challenge-games/              # Microsserviço 3
│   ├── Program.cs                     # ✨ Configurado com Serilog + OpenTelemetry
│   ├── appsettings.json              # ✨ URLs do Seq e Jaeger
│   └── Controllers/
│       └── GamesController.cs        # ✨ Logs e traces instrumentados
│
└── tech-challenge-observability/      # Infrastructure
    └── docker-compose.yml             # ✨ Seq + Jaeger + outros containers
```

---

## ⚙️ Configurações Realizadas

### 1. Instalação de Pacotes NuGet

Em **cada um dos três microsserviços**, foram instalados os seguintes pacotes:

```bash
# Pacotes de Logging
dotnet add package Serilog.AspNetCore
dotnet add package Serilog.Sinks.Seq
dotnet add package Serilog.Enrichers.Environment
dotnet add package Serilog.Enrichers.Thread

# Pacotes de Tracing
dotnet add package OpenTelemetry.Exporter.Jaeger
dotnet add package OpenTelemetry.Extensions.Hosting
dotnet add package OpenTelemetry.Instrumentation.AspNetCore
dotnet add package OpenTelemetry.Instrumentation.Http
dotnet add package OpenTelemetry.Instrumentation.SqlClient
```

### 2. Configuração do Program.cs

Em cada microsserviço, o `Program.cs` foi modificado para incluir:

#### Imports necessários:
```csharp
using OpenTelemetry.Resources;
using OpenTelemetry.Trace;
using Serilog;
using Serilog.Events;
```

#### Configuração do Serilog:
```csharp
Log.Logger = new LoggerConfiguration()
    .ReadFrom.Configuration(builder.Configuration)
    .Enrich.FromLogContext()
    .Enrich.WithProperty("ServiceName", "UsersService") // ou PaymentsService ou GamesService
    .Enrich.WithMachineName()
    .Enrich.WithThreadId()
    .WriteTo.Console()
    .WriteTo.Seq("http://localhost:5341")
    .CreateLogger();

builder.Host.UseSerilog();
```

#### Configuração do OpenTelemetry:
```csharp
builder.Services.AddOpenTelemetry()
    .WithTracing(tracerProviderBuilder =>
    {
        tracerProviderBuilder
            .AddSource("UsersService") // ou PaymentsService ou GamesService
            .SetResourceBuilder(
                ResourceBuilder.CreateDefault()
                    .AddService(serviceName: "users-service", serviceVersion: "1.0.0"))
            .AddAspNetCoreInstrumentation()
            .AddHttpClientInstrumentation()
            .AddSqlClientInstrumentation()
            .AddJaegerExporter(options =>
            {
                options.AgentHost = "localhost";
                options.AgentPort = 6831;
            });
    });
```

#### Middleware de logging:
```csharp
app.UseSerilogRequestLogging(options =>
{
    options.MessageTemplate = "HTTP {RequestMethod} {RequestPath} responded {StatusCode} in {Elapsed:0.0000} ms";
});
```

### 3. Configuração do appsettings.json

Em cada microsserviço:

```json
{
  "Serilog": {
    "Using": ["Serilog.Sinks.Seq"],
    "MinimumLevel": {
      "Default": "Information",
      "Override": {
        "Microsoft": "Warning",
        "System": "Warning"
      }
    },
    "WriteTo": [
      {
        "Name": "Console"
      },
      {
        "Name": "Seq",
        "Args": {
          "serverUrl": "http://localhost:5341"
        }
      }
    ],
    "Enrich": ["FromLogContext", "WithMachineName", "WithThreadId"],
    "Properties": {
      "Application": "UsersService"
    }
  }
}
```

### 4. Instrumentação nos Controllers

Em cada controller, foram adicionados:

```csharp
private readonly ILogger<UsersController> _logger;
private readonly ActivitySource _activitySource;

public UsersController(ILogger<UsersController> logger)
{
    _logger = logger;
    _activitySource = new ActivitySource("UsersService");
}

[HttpGet("{id}")]
public async Task<IActionResult> GetUser(int id)
{
    using var activity = _activitySource.StartActivity("GetUser");
    activity?.SetTag("user.id", id);

    _logger.LogInformation("Buscando usuário {UserId}", id);
    
    // ... lógica do controller
}
```

### 5. Docker Compose

O `docker-compose.yml` foi configurado com Seq e Jaeger:

```yaml
seq:
  image: datalust/seq:2024.1
  container_name: fcg-seq
  ports:
    - "5341:80"

jaeger:
  image: jaegertracing/all-in-one:latest
  container_name: fcg-jaeger
  ports:
    - "16686:16686"  # UI
    - "6831:6831/udp"  # Agent
```

---

## 🚀 Como Executar

### 1. Subir Infrastructure

```bash
cd tech-challenge-observability
docker-compose up -d
```

### 2. Executar Microsserviços

```bash
# Terminal 1
cd tech-challenge-users
dotnet run

# Terminal 2
cd tech-challenge-payments
dotnet run

# Terminal 3
cd tech-challenge-games
dotnet run
```

### 3. Acessar Ferramentas

- **Seq**: http://localhost:5341
- **Jaeger**: http://localhost:16686

---

## 📊 Demonstração

### Seq - Logs Centralizados

**Filtros Úteis:**
```
ServiceName = 'UsersService'       → Logs do Users Service
ServiceName = 'PaymentsService'    → Logs do Payments Service
@Level = 'Error'                   → Apenas erros
UserId = 123                       → Logs de um usuário específico
```

### Jaeger - Rastreamento Distribuído

**Exemplo de Trace:**
```
payments-service: ProcessPayment (450ms)
├─ payments-service: ValidateUser (120ms)
│  └─ users-service: GetUser (80ms)        ← Comunicação entre serviços!
├─ payments-service: CheckGame (100ms)
│  └─ games-service: GetGameById (60ms)    ← Comunicação entre serviços!
└─ payments-service: SavePayment (180ms)
```

---

## 🎯 Benefícios Alcançados

### Antes
❌ Logs espalhados em 3 consoles  
❌ Impossível rastrear requisições  
❌ Troubleshooting demorado  
❌ Sem visibilidade de performance  

### Depois
✅ Logs centralizados e pesquisáveis  
✅ Rastreamento completo de requisições  
✅ Troubleshooting em segundos  
✅ Identificação imediata de gargalos  
✅ Correlação automática via TraceId  

---

**🎉 Observabilidade completa implementada com sucesso!**
