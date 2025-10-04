# Guia Técnico de Integração - ExecutiveAI Pro Platform

## 📋 Índice
1. [Visão Geral da Arquitetura](#visão-geral-da-arquitetura)
2. [Estrutura de Arquivos (PRESERVAR 100%)](#estrutura-de-arquivos-preservar-100)
3. [API Completa - Endpoints](#api-completa---endpoints)
4. [Modelos de Dados](#modelos-de-dados)
5. [Autenticação e Multi-Tenancy](#autenticação-e-multi-tenancy)
6. [Variáveis de Ambiente](#variáveis-de-ambiente)
7. [Como Integrar com Outro Sistema](#como-integrar-com-outro-sistema)
8. [Configuração de Deploy no Replit](#configuração-de-deploy-no-replit)

---

## Visão Geral da Arquitetura

### Stack Tecnológico
- **Frontend**: React 18 + TypeScript + Vite
- **Backend**: Express.js + TypeScript
- **Banco de Dados**: Supabase (PostgreSQL) + Sistema Multi-Tenant
- **Autenticação**: JWT (JSON Web Tokens)
- **Integração de Dados**: Google Calendar API, WhatsApp, iCal

### Portas Utilizadas
- **Frontend (Dev)**: 5000 (Vite)
- **Backend (Dev)**: 3001 (Express)
- **Backend (Prod)**: 3000 (Express)

### Fluxo de Dados
```
Cliente (Browser)
    ↓
Frontend React (Port 5000)
    ↓ (API Calls via Proxy/Direct)
Backend Express (Port 3001/3000)
    ↓
[Auth Middleware → JWT Validation]
    ↓
[Multi-Tenant Filter → clientId → tenantId]
    ↓
Supabase/Mock Data → Response
```

---

## Estrutura de Arquivos (PRESERVAR 100%)

### ⚠️ ARQUIVOS CRÍTICOS - NÃO DELETAR

#### Configuração do Projeto
```
/
├── .replit                    # Configuração Replit - ESSENCIAL
├── package.json              # Dependências - ESSENCIAL
├── package-lock.json         # Lock de dependências
├── vite.config.js           # Configuração Vite - ESSENCIAL
├── tsconfig.json            # TypeScript config
├── tsconfig.app.json        # TypeScript app config
├── tsconfig.node.json       # TypeScript node config
├── tailwind.config.ts       # Tailwind CSS config
├── postcss.config.js        # PostCSS config
└── eslint.config.js         # ESLint config
```

#### Backend - Servidor Express
```
/server
├── index.ts                 # Servidor principal - ESSENCIAL
├── routes/
│   ├── auth.ts             # Autenticação JWT - ESSENCIAL
│   ├── dashboard.ts        # Endpoints principais - ESSENCIAL
│   ├── credentials.ts      # Gerenciamento de credenciais
│   └── automation.ts       # Sistema de automação
├── middleware/
│   └── auth.ts             # Middleware JWT - ESSENCIAL
└── lib/
    ├── supabase.ts         # Cliente Supabase base
    ├── dynamicSupabase.ts  # Cliente Supabase dinâmico - ESSENCIAL
    ├── credentialsManager.ts # Gerenciamento seguro de credenciais
    ├── clientMonitor.ts    # Monitor de clientes
    ├── automationManager.ts # Sistema de automação
    └── automationLogger.ts # Logger de automação
```

#### Frontend - React App
```
/src
├── main.tsx                # Entry point - ESSENCIAL
├── App.tsx                 # Router principal - ESSENCIAL
├── index.css              # Estilos globais
├── contexts/
│   └── AuthContext.tsx    # Contexto de autenticação - ESSENCIAL
├── pages/
│   ├── Dashboard.tsx      # Dashboard principal
│   ├── ClientPage.tsx     # Página de clientes
│   ├── CalendarPage.tsx   # Calendário
│   ├── AnalysisPage.tsx   # Análises
│   ├── SettingsPage.tsx   # Configurações
│   └── NotFound.tsx       # 404
├── components/
│   ├── PageShell.tsx      # Layout wrapper - ESSENCIAL
│   ├── HeaderNavigation.tsx
│   ├── MobileHeader.tsx
│   ├── BottomNav.tsx
│   └── ui/                # Componentes shadcn/ui
└── lib/
    └── queryClient.ts     # React Query config - ESSENCIAL
```

#### Arquivos de Dados Persistentes
```
/data
├── credentials.json        # Credenciais criptografadas - PRESERVAR
├── automation_state.json   # Estado da automação - PRESERVAR
└── automation.log         # Logs de automação
```

#### Documentação
```
/
├── README.md                     # Documentação principal
├── INTEGRATION_GUIDE.md          # Este guia (NOVO)
├── GOOGLE_CALENDAR_SETUP.md      # Setup Google Calendar
└── replit.md                     # Histórico do projeto
```

---

## API Completa - Endpoints

### Base URL
- **Desenvolvimento**: `http://localhost:3001`
- **Produção**: `https://[seu-dominio].replit.app`

### 1. Autenticação (`/auth`)

#### POST `/auth/login`
Realiza login e retorna token JWT.

**Request Body:**
```json
{
  "email": "admin@empresa.com",
  "password": "123456"
}
```

**Response (200):**
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "1",
    "email": "admin@empresa.com",
    "name": "Administrador",
    "role": "admin"
  },
  "client": {
    "id": "1",
    "name": "Sua Empresa",
    "email": "contato@empresa.com",
    "plan_type": "pro"
  },
  "credentials": {
    "whatsapp": true,
    "evolution_api": true,
    "supabase_configured": true,
    "n8n_configured": true
  }
}
```

#### GET `/auth/validate`
Valida token JWT existente.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "user": { /* mesmo formato do login */ },
  "client": { /* mesmo formato do login */ },
  "credentials": { /* mesmo formato do login */ }
}
```

---

### 2. Dashboard (`/api`)

#### GET `/api/dashboard-data`
Retorna lista de clientes com dados do tenant.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "tenant_id": "tenant_a",
      "telefone": "553172380072@s.whatsapp.net",
      "nome_completo": "Ellen Viana",
      "email_principal": "daviemericko03@gmail.com",
      "status_atendimento": "pause",
      "primeiro_contato": "2025-09-11T23:48:58.869Z",
      "ultimo_contato": "2025-09-13T12:01:01.959Z",
      "total_registros": 19,
      "tem_dados_cliente": true,
      "tem_historico_chat": true,
      "mensagens_cliente": "...",
      "mensagens_agente": "..."
    }
  ],
  "source": "dynamic_supabase",
  "message": "Dados carregados com sucesso"
}
```

#### GET `/api/client/:clientId`
Retorna detalhes de um cliente específico.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "data": { /* mesmo formato do dashboard-data */ },
  "source": "dynamic_supabase"
}
```

#### PUT `/api/client/:clientId/status`
Atualiza status de atendimento do cliente.

**Headers:**
```
Authorization: Bearer <token>
```

**Request Body:**
```json
{
  "status": "active"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Status atualizado com sucesso"
}
```

#### GET `/api/calendar-events`
Retorna eventos do Google Calendar.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": "sgl265apj20o0e75u6u6ff8do0",
      "title": "Ellen Viana",
      "description": "553172380072@s.whatsapp.net",
      "date": "2025-09-12",
      "time": "12:00",
      "duration": 50,
      "type": "video",
      "client": "daviemericko03@gmail.com",
      "status": "confirmed",
      "meetLink": "https://meet.google.com/ysi-dskk-aqg"
    }
  ],
  "source": "google_calendar",
  "total": 5
}
```

#### POST `/api/create-calendar-event`
Cria novo evento no Google Calendar.

**Headers:**
```
Authorization: Bearer <token>
```

**Request Body:**
```json
{
  "summary": "Reunião Cliente",
  "description": "Reunião com cliente XYZ",
  "startDateTime": "2025-10-10T14:00:00-03:00",
  "endDateTime": "2025-10-10T15:00:00-03:00",
  "attendeeEmail": "cliente@email.com",
  "meetingType": "online"
}
```

**Response (200):**
```json
{
  "success": true,
  "event": {
    "id": "...",
    "htmlLink": "...",
    "hangoutLink": "..."
  }
}
```

#### GET `/api/test-connections`
Testa status de todas as integrações.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "connections": {
    "timestamp": "2025-10-04T11:00:00.000Z",
    "clientId": "1",
    "tenantId": "tenant_a",
    "supabase": {
      "status": "connected",
      "message": "Conexão estabelecida com sucesso",
      "hasCredentials": true
    },
    "google_calendar": {
      "status": "connected",
      "message": "Conexão estabelecida com sucesso",
      "hasCredentials": true
    },
    "whatsapp": {
      "status": "not_configured",
      "message": "Credenciais não configuradas",
      "hasCredentials": false
    },
    "dashboard_data": {
      "source": "dynamic_supabase",
      "count": 2,
      "data": [...]
    }
  },
  "message": "Status das conexões atualizado"
}
```

---

### 3. Automação (`/api/automation`)

#### GET `/api/automation/status`
Status do sistema de automação.

**Headers:**
```
Authorization: Bearer <token>
```

**Response (200):**
```json
{
  "success": true,
  "automation": {
    "isRunning": true,
    "startedAt": "2025-10-04T11:07:38.000Z",
    "globalStats": {
      "totalExecutions": 405,
      "totalNewClientsDetected": 0,
      "totalEventsCreated": 0,
      "totalErrors": 270
    },
    "settings": {
      "detectionIntervalMinutes": 2,
      "processingEnabled": true,
      "maxRetries": 3
    },
    "clientExecutions": {
      "1-tenant_a": {
        "lastRun": "...",
        "status": "running",
        "totalExecutions": 135
      }
    }
  }
}
```

#### GET `/api/automation/global-stats`
Estatísticas globais (somente admin).

#### GET `/api/automation/logs`
Logs recentes da automação.

---

### 4. Credenciais (`/credentials`)

#### PUT `/credentials/:integrationType`
Salva credenciais de integração.

**Tipos válidos:**
- `supabase`
- `google_calendar`
- `google_meet`
- `whatsapp`
- `evolution_api`
- `n8n`

**Headers:**
```
Authorization: Bearer <token>
```

**Request Body (exemplo Supabase):**
```json
{
  "url": "https://xxx.supabase.co",
  "anonKey": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Credenciais salvas com sucesso"
}
```

#### GET `/credentials/:integrationType`
Recupera credenciais de integração.

#### GET `/credentials/`
Lista status de todas as credenciais.

#### POST `/credentials/test/:integrationType`
Testa conexão com integração.

---

## Modelos de Dados

### User (JWT Payload)
```typescript
interface User {
  userId: string;
  email: string;
  clientId: string;
}
```

### Client
```typescript
interface Client {
  id: string;
  name: string;
  email: string;
  plan_type: 'starter' | 'pro' | 'enterprise';
}
```

### DashboardCompleteV5 (Dados do Cliente)
```typescript
interface DashboardCompleteV5 {
  telefone: string;                    // ID único do cliente
  nome_completo: string;
  email_principal: string;
  status_atendimento: string;          // 'active' | 'pause' | 'completed'
  setor_atual: string | null;
  ativo: boolean | null;
  tipo_reuniao_atual: string | null;
  primeiro_contato: string;            // ISO timestamp
  ultimo_contato: string;              // ISO timestamp
  total_registros: number;
  registros_dados_cliente: number;
  total_mensagens_chat: number;
  total_transcricoes: number;
  fontes_dados: number;
  tem_dados_cliente: boolean;
  tem_historico_chat: boolean;
  tem_transcricoes: boolean;
  ultima_atividade: string;            // ISO timestamp
  id_reuniao_atual: string | null;
  ultima_transcricao: string;
  mensagens_cliente: string;
  mensagens_agente: string;
  tenant_id: string;                   // Multi-tenancy
}
```

### CalendarEvent
```typescript
interface CalendarEvent {
  id: string;
  title: string;
  description: string;
  date: string;                        // YYYY-MM-DD
  time: string;                        // HH:MM
  duration: number;                    // minutos
  type: 'video' | 'presencial';
  client: string;
  status: 'confirmed' | 'pending' | 'cancelled';
  location?: string;
  meetLink?: string;
}
```

### Integration Credentials

**Supabase:**
```typescript
interface SupabaseCredentials {
  url: string;
  anonKey: string;
}
```

**Google Calendar:**
```typescript
interface GoogleCalendarCredentials {
  clientId: string;
  clientSecret: string;
  refreshToken: string;
}
```

**WhatsApp:**
```typescript
interface WhatsAppCredentials {
  phoneNumber: string;
  apiKey: string;
}
```

---

## Autenticação e Multi-Tenancy

### Sistema de Autenticação JWT

1. **Login**: POST `/auth/login` retorna token JWT
2. **Token JWT contém**: `{ userId, email, clientId }`
3. **Validade**: 24 horas
4. **Header necessário**: `Authorization: Bearer <token>`

### Middleware de Autenticação
Todos os endpoints (exceto `/auth/login`) requerem:
```javascript
headers: {
  'Authorization': `Bearer ${token}`
}
```

### Arquitetura Multi-Tenant

```typescript
// Mapeamento clientId → tenantId
const clientTenantMapping = {
  '1': 'tenant_a',  // Admin Empresa A
  '2': 'tenant_b',  // Gestor Empresa B  
  '3': 'tenant_c'   // Executivo Demo
};
```

**Fluxo de Isolamento de Dados:**
1. Token JWT é validado → extrai `clientId`
2. `clientId` é mapeado para `tenantId`
3. Queries ao Supabase filtram por `tenant_id`
4. Cada cliente vê apenas seus próprios dados

**Exemplo de Query:**
```typescript
const { data } = await supabase
  .from('dashboard_completo_v5')
  .select('*')
  .eq('tenant_id', tenantId)  // ← Isolamento de dados
  .order('ultimo_contato', { ascending: false });
```

---

## Variáveis de Ambiente

### Obrigatórias em Produção

```bash
# Autenticação
JWT_SECRET=seu_jwt_secret_super_seguro_aqui

# Criptografia de Credenciais
CREDENTIALS_ENCRYPTION_KEY_BASE64=chave_base64_32_bytes_aqui
# Gerar com: openssl rand -base64 32

# Supabase (Opcional - usa credenciais por cliente)
REACT_APP_SUPABASE_URL=https://xxx.supabase.co
REACT_APP_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Google Calendar (Opcional - usa credenciais por cliente)
GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=GOCSPX-xxx
GOOGLE_REFRESH_TOKEN=1//xxx

# Servidor
PORT=3000
NODE_ENV=production
FRONTEND_URL=https://seu-dominio.replit.app
```

### Opcionais

```bash
# iCal Feed
ICAL_URL=https://calendar.google.com/calendar/ical/xxx

# Customização do Cliente Default
CLIENT_LOGIN_EMAIL=admin@empresa.com
CLIENT_LOGIN_PASSWORD_HASH=$2b$10$xxx...
CLIENT_USER_NAME=Administrador
CLIENT_COMPANY_NAME=Sua Empresa
CLIENT_COMPANY_EMAIL=contato@empresa.com
CLIENT_PLAN_TYPE=pro

# Configuração de Automação
CLIENT_DETECTION_INTERVAL_MINUTES=2
AUTOMATION_PROCESSING_ENABLED=true
AUTOMATION_PERSIST_STATE=true
AUTOMATION_MAX_RETRIES=3
AUTOMATION_RETRY_DELAY_SECONDS=30
```

---

## Como Integrar com Outro Sistema

### Opção 1: API REST (Recomendado)

Conecte seu dashboard Trello+Notion com esta plataforma via API REST:

**Exemplo: Buscar Dados de Clientes**
```javascript
// No seu dashboard Trello+Notion
async function fetchExecutiveAIClients() {
  const token = 'seu_token_jwt_aqui';
  
  const response = await fetch('http://localhost:3001/api/dashboard-data', {
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    }
  });
  
  const result = await response.json();
  
  if (result.success) {
    // Integrar dados no seu dashboard
    const clients = result.data;
    // ... usar dados
  }
}
```

**Exemplo: Criar Card no Trello com Dados de Cliente**
```javascript
async function createTrelloCardFromClient(client) {
  // 1. Buscar dados do ExecutiveAI
  const execData = await fetchClientFromExecutiveAI(client.telefone);
  
  // 2. Criar card no Trello
  await fetch('https://api.trello.com/1/cards', {
    method: 'POST',
    body: JSON.stringify({
      name: execData.nome_completo,
      desc: `Email: ${execData.email_principal}\nStatus: ${execData.status_atendimento}`,
      idList: 'sua_lista_id'
    })
  });
}
```

### Opção 2: Webhook System

Implemente webhooks para receber atualizações:

```javascript
// No backend do ExecutiveAI (adicionar em server/routes/dashboard.ts)
router.put('/client/:clientId/status', authenticateToken, async (req, res) => {
  // ... atualizar status ...
  
  // Notificar sistema externo via webhook
  if (process.env.WEBHOOK_URL) {
    await fetch(process.env.WEBHOOK_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        event: 'client_status_updated',
        clientId: paramClientId,
        newStatus: status,
        timestamp: new Date().toISOString()
      })
    });
  }
  
  res.json({ success: true });
});
```

### Opção 3: Compartilhar Banco de Dados

Se ambos os sistemas usam Supabase:

```javascript
// Mesmo tenant_id em ambos os sistemas
// ExecutiveAI: usa tenant_id para clientes
// Trello+Notion: usa tenant_id para boards/workspaces

// Query que une dados dos dois sistemas
const { data } = await supabase
  .from('dashboard_completo_v5')
  .select(`
    *,
    trello_boards(*)
  `)
  .eq('tenant_id', 'tenant_a');
```

### Opção 4: SSE (Server-Sent Events) para Real-Time

```javascript
// Adicionar em server/index.ts
app.get('/api/events', authenticateToken, (req, res) => {
  res.setHeader('Content-Type', 'text/event-stream');
  res.setHeader('Cache-Control', 'no-cache');
  res.setHeader('Connection', 'keep-alive');
  
  const sendUpdate = (data) => {
    res.write(`data: ${JSON.stringify(data)}\n\n`);
  };
  
  // Enviar atualizações quando houver mudanças
  const interval = setInterval(() => {
    sendUpdate({ type: 'ping', timestamp: Date.now() });
  }, 30000);
  
  req.on('close', () => clearInterval(interval));
});
```

---

## Configuração de Deploy no Replit

### Arquivo .replit (JÁ CONFIGURADO)
```toml
modules = ["nodejs-20", "web"]

[deployment]
deploymentTarget = "autoscale"
run = ["npm", "run", "start"]
build = ["npm", "run", "build"]

[workflows]
runButton = "Project"

[[workflows.workflow]]
name = "Start application"
author = "agent"

[[workflows.workflow.tasks]]
task = "shell.exec"
args = "npm run dev"
waitForPort = 5000

[workflows.workflow.metadata]
outputType = "webview"
```

### Scripts package.json (JÁ CONFIGURADOS)
```json
{
  "scripts": {
    "dev": "concurrently \"npm run server\" \"npm run client\"",
    "client": "vite",
    "server": "tsx server/index.ts",
    "build": "vite build",
    "start": "npm run build && NODE_ENV=production tsx server/index.ts"
  }
}
```

### Checklist de Deploy

✅ **Antes de fazer deploy:**
1. [ ] Configurar todas as variáveis de ambiente no Replit Secrets
2. [ ] Verificar se `JWT_SECRET` está configurado
3. [ ] Verificar se `CREDENTIALS_ENCRYPTION_KEY_BASE64` está configurado
4. [ ] Testar build: `npm run build`
5. [ ] Testar produção localmente: `npm start`
6. [ ] Verificar se `/data` está no .gitignore (dados sensíveis)
7. [ ] Fazer backup de `/data/credentials.json`

✅ **Deploy no Replit:**
1. Clicar em "Deploy"
2. Escolher "Autoscale Deployment"
3. Configurar domínio personalizado (opcional)
4. Aguardar build e deploy automático

---

## Preservação de Arquivos no Replit

### Arquivos SEMPRE Preservados
- Todo código em `/src` e `/server`
- Configurações em `/` (.replit, package.json, etc)
- Dados em `/data` (credenciais, estado)
- Assets em `/attached_assets`

### Arquivos Ignorados (.gitignore)
```gitignore
node_modules/
dist/
.env
.env.local
data/credentials.json    # Credenciais sensíveis
data/automation.log      # Logs podem ser grandes
```

### Backup Automático
O Replit faz backup automático via:
1. **Git commits** (histórico de código)
2. **Checkpoints** (snapshots do projeto completo)
3. **File History** (histórico individual de arquivos)

### Como Garantir Preservação na Integração

```bash
# 1. Fazer backup manual antes de integrar
cp -r data data_backup_$(date +%Y%m%d)

# 2. Commit tudo antes de mudanças
git add .
git commit -m "Backup antes de integração com Trello+Notion"

# 3. Criar checkpoint no Replit
# (usar interface do Replit: Tools > Checkpoints > Create)

# 4. Documentar arquivos críticos
echo "data/credentials.json" >> CRITICAL_FILES.txt
echo "data/automation_state.json" >> CRITICAL_FILES.txt
```

---

## Resumo para Integração Rápida

### Para conectar seu dashboard Trello+Notion:

1. **Obter Token JWT:**
   ```bash
   POST /auth/login
   # Salvar token retornado
   ```

2. **Buscar Dados:**
   ```bash
   GET /api/dashboard-data
   Authorization: Bearer <token>
   ```

3. **Criar Automação:**
   ```javascript
   // Polling a cada 5 minutos
   setInterval(async () => {
     const data = await fetchExecutiveAIData();
     syncWithTrello(data);
   }, 300000);
   ```

4. **Webhooks (opcional):**
   ```bash
   # Adicionar WEBHOOK_URL nas variáveis de ambiente
   # Sistema notificará seu dashboard nas mudanças
   ```

### Endpoints Essenciais
- ✅ Autenticação: `/auth/login`
- ✅ Dados: `/api/dashboard-data`
- ✅ Cliente específico: `/api/client/:id`
- ✅ Calendário: `/api/calendar-events`
- ✅ Status: `/api/test-connections`

### Arquivos para NÃO Modificar
- `/server/index.ts` (servidor principal)
- `/server/middleware/auth.ts` (autenticação)
- `/server/lib/dynamicSupabase.ts` (conexão BD)
- `/.replit` (config Replit)
- `/vite.config.js` (config Vite)

---

## Suporte e Troubleshooting

### Problemas Comuns

**Erro 401 Unauthorized:**
- Verificar se token JWT está no header
- Verificar se token não expirou (24h)
- Renovar token com `/auth/login`

**Erro 403 Forbidden:**
- Verificar se clientId tem acesso ao tenantId
- Verificar mapeamento em `clientTenantMapping`

**Dados vazios:**
- Verificar se Supabase está configurado
- Verificar se credenciais estão salvas
- Usar `/api/test-connections` para diagnosticar

**Porta em uso:**
- Frontend deve usar porta 5000
- Backend deve usar porta 3001 (dev) ou 3000 (prod)
- Verificar se não há conflitos

### Logs e Debug

```bash
# Ver logs do servidor
tail -f data/automation.log

# Ver status da automação
GET /api/automation/status

# Testar conexões
GET /api/test-connections
```

---

**Última atualização:** 04/10/2025  
**Versão da plataforma:** 1.0.0  
**Compatibilidade:** Node.js 20+, React 18+
