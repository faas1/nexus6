# Arquitetura de Dados - ExecutiveAI Pro

## 🗂️ Estrutura de Dados Multi-Tenant

### Conceito de Multi-Tenancy

```
┌─────────────────────────────────────────────┐
│          Aplicação ExecutiveAI Pro          │
├─────────────────────────────────────────────┤
│                                             │
│  Cliente 1 (Empresa A)  ←→  tenant_a       │
│  Cliente 2 (Empresa B)  ←→  tenant_b       │
│  Cliente 3 (Demo)       ←→  tenant_c       │
│                                             │
└─────────────────────────────────────────────┘
```

### Fluxo de Isolamento de Dados

```
1. Usuário faz login
   ↓
2. JWT gerado com clientId
   ↓
3. Requisição com JWT
   ↓
4. Middleware valida JWT → extrai clientId
   ↓
5. clientId mapeado para tenantId
   ↓
6. Query filtrada por tenant_id
   ↓
7. Retorna apenas dados do tenant
```

---

## 📊 Modelos de Dados Completos

### 1. Usuários e Autenticação

#### Estrutura de Usuário
```typescript
interface User {
  id: string;              // '1', '2', '3'
  email: string;           // 'admin@empresa.com'
  password: string;        // Hash bcrypt
  name: string;            // 'Administrador'
  role: 'admin' | 'user';  // Papel do usuário
}
```

#### Estrutura de Cliente (Empresa)
```typescript
interface Client {
  id: string;                                          // '1', '2', '3'
  name: string;                                        // 'Sua Empresa'
  email: string;                                       // 'contato@empresa.com'
  plan_type: 'starter' | 'pro' | 'enterprise';        // Tipo de plano
}
```

#### JWT Token Payload
```typescript
interface JWTPayload {
  userId: string;          // ID do usuário
  email: string;           // Email do usuário
  clientId: string;        // ID do cliente/empresa
  iat: number;             // Issued at (timestamp)
  exp: number;             // Expiration (timestamp + 24h)
}
```

---

### 2. Dados de Clientes/Leads (Dashboard)

#### Tabela: dashboard_completo_v5

**Campos Principais:**
```typescript
interface DashboardCompleteV5 {
  // Identificação
  telefone: string;                    // PK - '553172380072@s.whatsapp.net'
  nome_completo: string;               // 'Ellen Viana'
  email_principal: string;             // 'email@exemplo.com'
  tenant_id: string;                   // 'tenant_a' - ISOLAMENTO
  
  // Status e Controle
  status_atendimento: string;          // 'active' | 'pause' | 'completed'
  setor_atual: string | null;          // 'vendas' | 'suporte' | null
  ativo: boolean | null;               // true/false/null
  tipo_reuniao_atual: string | null;   // 'online' | 'presencial' | null
  
  // Timestamps
  primeiro_contato: string;            // ISO 8601 - '2025-09-11T23:48:58.869Z'
  ultimo_contato: string;              // ISO 8601 - '2025-09-13T12:01:01.959Z'
  ultima_atividade: string;            // ISO 8601
  ultima_transcricao: string;          // ISO 8601
  
  // Métricas
  total_registros: number;             // Total de registros no sistema
  registros_dados_cliente: number;     // Registros com dados pessoais
  total_mensagens_chat: number;        // Total de mensagens
  total_transcricoes: number;          // Total de transcrições
  fontes_dados: number;                // Número de fontes de dados
  
  // Flags booleanas
  tem_dados_cliente: boolean;          // Possui dados pessoais?
  tem_historico_chat: boolean;         // Possui histórico de chat?
  tem_transcricoes: boolean;           // Possui transcrições?
  
  // Dados de Reunião
  id_reuniao_atual: string | null;     // ID do evento Google Calendar
  
  // Conteúdo de Conversas
  mensagens_cliente: string;           // Últimas mensagens do cliente
  mensagens_agente: string;            // Últimas respostas do agente
  todas_mensagens_chat?: string;       // Histórico completo (opcional)
  primeira_mensagem?: string;          // Primeira mensagem (opcional)
  ultima_mensagem?: string;            // Última mensagem (opcional)
  
  // Transcrições
  ultima_transcricao_completa?: string; // Transcrição completa (opcional)
  ultimo_resumo_estruturado?: string;   // Resumo estruturado (opcional)
}
```

**Índices Importantes:**
```sql
CREATE INDEX idx_tenant_id ON dashboard_completo_v5(tenant_id);
CREATE INDEX idx_ultimo_contato ON dashboard_completo_v5(ultimo_contato DESC);
CREATE INDEX idx_status ON dashboard_completo_v5(status_atendimento);
```

**Query Típica:**
```typescript
const { data } = await supabase
  .from('dashboard_completo_v5')
  .select('*')
  .eq('tenant_id', tenantId)  // ← FILTRO DE ISOLAMENTO
  .order('ultimo_contato', { ascending: false });
```

---

### 3. Credenciais Criptografadas

#### Estrutura de Armazenamento
```typescript
// Em memória (Map)
credentialsStorage: Map<clientId, Map<integrationType, encryptedData>>

// Exemplo:
{
  '1': {
    'supabase': 'iv:authTag:encryptedData',
    'google_calendar': 'iv:authTag:encryptedData',
    'whatsapp': 'iv:authTag:encryptedData'
  },
  '2': {
    'supabase': 'iv:authTag:encryptedData'
  }
}
```

#### Tipos de Credenciais

**Supabase:**
```typescript
interface SupabaseCredentials {
  url: string;              // 'https://xxx.supabase.co'
  anonKey: string;          // 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
}
```

**Google Calendar:**
```typescript
interface GoogleCalendarCredentials {
  clientId: string;         // 'xxx.apps.googleusercontent.com'
  clientSecret: string;     // 'GOCSPX-xxx'
  refreshToken: string;     // '1//xxx'
}
```

**WhatsApp:**
```typescript
interface WhatsAppCredentials {
  phoneNumber: string;      // '+5531999999999'
  apiKey: string;           // 'api_key_here'
}
```

**Evolution API:**
```typescript
interface EvolutionAPICredentials {
  api_url: string;          // 'https://api.evolution.com'
  api_key: string;          // 'api_key_here'
}
```

**N8N:**
```typescript
interface N8NCredentials {
  webhook_url: string;      // 'https://n8n.io/webhook/xxx'
  api_key?: string;         // API key (opcional)
}
```

#### Arquivo de Persistência
**Localização:** `/data/credentials.json`

**Formato:**
```json
{
  "1": {
    "supabase": "aef123:bcd456:xyz789encrypted...",
    "google_calendar": "def456:ghi789:abc123encrypted..."
  },
  "2": {
    "supabase": "xyz789:mno012:pqr345encrypted..."
  }
}
```

**⚠️ SEGURANÇA:**
- Dados criptografados com AES-256-GCM
- Chave de 32 bytes (CREDENTIALS_ENCRYPTION_KEY_BASE64)
- Cada credencial tem IV e Auth Tag únicos
- Arquivo NÃO deve estar no Git

---

### 4. Estado da Automação

#### Estrutura AutomationState
```typescript
interface AutomationState {
  isRunning: boolean;                    // Sistema está rodando?
  startedAt: string;                     // Timestamp de início
  
  lastExecutions: Record<string, {       // Últimas execuções por cliente
    clientId: string;                    // '1', '2', '3'
    tenantId: string;                    // 'tenant_a', 'tenant_b', etc
    lastRun: string;                     // Timestamp última execução
    lastSuccess: string | null;          // Timestamp último sucesso
    lastError: string | null;            // Mensagem de erro
    consecutiveErrors: number;           // Contador de erros consecutivos
    totalExecutions: number;             // Total de execuções
    totalNewClientsDetected: number;     // Total de novos clientes
    totalEventsCreated: number;          // Total de eventos criados
    status: 'running' | 'paused' | 'error' | 'stopped';
  }>;
  
  globalStats: {
    totalExecutions: number;             // Total global de execuções
    totalNewClientsDetected: number;     // Total global de clientes
    totalEventsCreated: number;          // Total global de eventos
    totalErrors: number;                 // Total global de erros
    uptime: number;                      // Tempo de atividade (segundos)
  };
  
  settings: {
    detectionIntervalMinutes: number;    // Intervalo de detecção
    processingEnabled: boolean;          // Processamento habilitado?
    maxRetries: number;                  // Máximo de retentativas
  };
}
```

#### Arquivo de Persistência
**Localização:** `/data/automation_state.json`

**Formato:**
```json
{
  "isRunning": true,
  "startedAt": "2025-10-04T11:07:38.000Z",
  "lastExecutions": {
    "1-tenant_a": {
      "clientId": "1",
      "tenantId": "tenant_a",
      "lastRun": "2025-10-04T11:09:43.000Z",
      "lastSuccess": "2025-10-04T11:09:43.000Z",
      "lastError": null,
      "consecutiveErrors": 0,
      "totalExecutions": 135,
      "totalNewClientsDetected": 0,
      "totalEventsCreated": 0,
      "status": "running"
    }
  },
  "globalStats": {
    "totalExecutions": 405,
    "totalNewClientsDetected": 0,
    "totalEventsCreated": 0,
    "totalErrors": 270,
    "uptime": 3600
  },
  "settings": {
    "detectionIntervalMinutes": 2,
    "processingEnabled": true,
    "maxRetries": 3
  }
}
```

---

### 5. Cache de Idempotência de Eventos

#### Estrutura EventIdempotencyCache
```typescript
interface EventIdempotencyCache {
  [key: string]: {                       // key = `${clientKey}-${eventDate}`
    clientKey: string;                   // telefone ou email do cliente
    eventId: string;                     // ID do evento no Google Calendar
    createdAt: string;                   // Timestamp de criação
    eventDate: string;                   // Data do evento
    eventTitle: string;                  // Título do evento
  };
}
```

**Exemplo:**
```json
{
  "553172380072@s.whatsapp.net-2025-09-12": {
    "clientKey": "553172380072@s.whatsapp.net",
    "eventId": "sgl265apj20o0e75u6u6ff8do0",
    "createdAt": "2025-09-11T23:49:13.000Z",
    "eventDate": "2025-09-12",
    "eventTitle": "Ellen Viana"
  }
}
```

**Finalidade:**
- Evitar criação duplicada de eventos
- Limpar eventos antigos (>30 dias)
- Garantir idempotência nas operações

---

### 6. Cache de Clientes

#### Estrutura ClientCacheState
```typescript
interface ClientCacheState {
  clients: ClientRecord[];               // Lista de clientes
  lastUpdate: Date;                      // Última atualização
  lastCheck: Date;                       // Última verificação
}

interface ClientRecord {
  id: string;                            // telefone (ID único)
  telefone: string;
  nome_completo: string;
  email_principal: string;
  tenant_id: string;
  primeiro_contato: string;
  ultimo_contato: string | null;
  [key: string]: any;                    // Outros campos do dashboard
}
```

**Armazenamento:**
```typescript
// Em memória (Map)
clientCache: Map<string, ClientCacheState>

// Exemplo:
{
  '1-tenant_a': {
    clients: [
      { id: '553172380072@s.whatsapp.net', ... },
      { id: '553192267220@s.whatsapp.net', ... }
    ],
    lastUpdate: Date('2025-10-04T11:07:48.000Z'),
    lastCheck: Date('2025-10-04T11:09:48.000Z')
  }
}
```

**Configuração:**
```typescript
const CACHE_TIMEOUT_MINUTES = 5;           // Cache expira em 5 minutos
const MIN_POLLING_INTERVAL_SECONDS = 30;   // Mínimo entre verificações
```

---

### 7. Eventos de Calendário

#### Estrutura CalendarEvent (Google Calendar)
```typescript
interface GoogleCalendarEvent {
  kind: 'calendar#event';
  etag: string;
  id: string;                              // 'sgl265apj20o0e75u6u6ff8do0'
  status: 'confirmed' | 'tentative' | 'cancelled';
  htmlLink: string;                        // Link web para o evento
  created: string;                         // ISO timestamp
  updated: string;                         // ISO timestamp
  summary: string;                         // Título do evento
  description?: string;                    // Descrição
  creator: {
    email: string;
  };
  organizer: {
    email: string;
    self: boolean;
  };
  start: {
    dateTime: string;                      // ISO timestamp com timezone
    timeZone: string;                      // 'America/Sao_Paulo'
  };
  end: {
    dateTime: string;
    timeZone: string;
  };
  iCalUID: string;
  sequence: number;
  attendees?: Array<{
    email: string;
    responseStatus: 'needsAction' | 'accepted' | 'declined';
  }>;
  hangoutLink?: string;                    // Google Meet link
  conferenceData?: {
    entryPoints: Array<{
      entryPointType: 'video';
      uri: string;
      label: string;
    }>;
    conferenceSolution: {
      key: { type: 'hangoutsMeet' };
      name: 'Google Meet';
      iconUri: string;
    };
    conferenceId: string;
  };
  reminders: {
    useDefault: boolean;
  };
  eventType: 'default' | 'outOfOffice';
}
```

#### Formato Simplificado para Frontend
```typescript
interface CalendarEvent {
  id: string;
  title: string;
  description: string;
  date: string;                            // 'YYYY-MM-DD'
  time: string;                            // 'HH:MM'
  duration: number;                        // minutos
  type: 'video' | 'presencial';
  client: string;                          // email ou nome
  status: 'confirmed' | 'pending' | 'cancelled';
  location?: string;
  meetLink?: string;
}
```

---

## 🔄 Fluxos de Dados

### Fluxo 1: Autenticação
```
1. POST /auth/login
   { email, password }
   ↓
2. Validar credenciais
   ↓
3. Gerar JWT com { userId, email, clientId }
   ↓
4. Retornar { token, user, client, credentials }
```

### Fluxo 2: Buscar Dados do Dashboard
```
1. GET /api/dashboard-data
   Header: Authorization: Bearer <token>
   ↓
2. Middleware valida JWT → extrai clientId
   ↓
3. Mapear clientId → tenantId
   ↓
4. Buscar credenciais Supabase do cliente
   ↓
5. Criar cliente Supabase dinâmico
   ↓
6. Query com filtro tenant_id
   ↓
7. Retornar dados isolados
```

### Fluxo 3: Automação de Detecção de Clientes
```
1. Timer dispara (cada 2 minutos)
   ↓
2. Para cada cliente ativo
   ↓
3. Buscar dados atuais do Supabase
   ↓
4. Comparar com cache anterior
   ↓
5. Detectar novos clientes (não no cache)
   ↓
6. Se novos clientes encontrados:
   ↓
7. Criar eventos no Google Calendar
   ↓
8. Verificar idempotência (evitar duplicatas)
   ↓
9. Atualizar cache e estado
   ↓
10. Salvar estado em arquivo
```

### Fluxo 4: Criação de Evento no Calendário
```
1. POST /api/create-calendar-event
   { summary, description, dateTime, attendee, meetingType }
   ↓
2. Validar JWT → extrair clientId
   ↓
3. Buscar credenciais Google Calendar
   ↓
4. Configurar OAuth2 Client
   ↓
5. Obter access token
   ↓
6. Criar evento no Google Calendar
   ↓
7. Se meetingType='online', adicionar Google Meet
   ↓
8. Retornar evento criado
```

---

## 🔒 Segurança de Dados

### Criptografia de Credenciais
```typescript
// Algoritmo: AES-256-GCM
function encrypt(text: string): string {
  const iv = crypto.randomBytes(16);                    // IV único
  const cipher = crypto.createCipheriv('aes-256-gcm', ENCRYPTION_KEY, iv);
  
  let encrypted = cipher.update(text, 'utf8', 'hex');
  encrypted += cipher.final('hex');
  
  const authTag = cipher.getAuthTag();                  // Tag de autenticação
  
  return iv.toString('hex') + ':' + authTag.toString('hex') + ':' + encrypted;
}
```

### Isolamento Multi-Tenant
```typescript
// SEMPRE filtrar por tenant_id
const { data } = await supabase
  .from('dashboard_completo_v5')
  .select('*')
  .eq('tenant_id', tenantId)  // ← CRÍTICO: Previne vazamento de dados
  .order('ultimo_contato', { ascending: false });
```

### Validação de JWT
```typescript
// Middleware de autenticação
export const authenticateToken = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({ error: 'Token required' });
  }
  
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = {
      userId: decoded.userId,
      email: decoded.email,
      clientId: decoded.clientId  // ← Usado para multi-tenancy
    };
    next();
  } catch (error) {
    return res.status(403).json({ error: 'Invalid token' });
  }
};
```

---

## 📁 Persistência de Dados

### Arquivos de Dados (Diretório /data)

| Arquivo | Conteúdo | Formato | Crítico |
|---------|----------|---------|---------|
| `credentials.json` | Credenciais criptografadas | JSON | ✅ SIM |
| `automation_state.json` | Estado da automação | JSON | ✅ SIM |
| `event_idempotency.json` | Cache de eventos | JSON | ⚠️ Importante |
| `automation.log` | Logs da automação | Text | ℹ️ Informativo |

### Backup e Restore

**Backup Manual:**
```bash
# Backup de credenciais
cp data/credentials.json data/credentials.backup.$(date +%Y%m%d_%H%M%S).json

# Backup de estado
cp data/automation_state.json data/automation_state.backup.$(date +%Y%m%d_%H%M%S).json
```

**Restore:**
```bash
# Restaurar credenciais
cp data/credentials.backup.YYYYMMDD_HHMMSS.json data/credentials.json

# Reiniciar servidor
npm run dev
```

---

## 🔗 Integração de Dados com Outros Sistemas

### Exemplo 1: Sincronizar com Trello

```typescript
// Buscar clientes do ExecutiveAI
const response = await fetch('http://localhost:3001/api/dashboard-data', {
  headers: { 'Authorization': `Bearer ${token}` }
});
const { data: clients } = await response.json();

// Para cada cliente, criar card no Trello
for (const client of clients) {
  await fetch('https://api.trello.com/1/cards', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      name: client.nome_completo,
      desc: `
        📧 ${client.email_principal}
        📱 ${client.telefone}
        📊 Status: ${client.status_atendimento}
        💬 Mensagens: ${client.total_mensagens_chat}
        📝 Transcrições: ${client.total_transcricoes}
      `,
      idList: 'sua_lista_trello_id',
      due: client.ultimo_contato,
      labels: [getStatusLabel(client.status_atendimento)]
    })
  });
}
```

### Exemplo 2: Webhook para Notion

```typescript
// Adicionar em server/routes/dashboard.ts
router.put('/client/:clientId/status', authenticateToken, async (req, res) => {
  const { status } = req.body;
  
  // ... atualizar status no Supabase ...
  
  // Notificar Notion via webhook
  if (process.env.NOTION_WEBHOOK_URL) {
    await fetch(process.env.NOTION_WEBHOOK_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        event: 'client_status_updated',
        clientId: paramClientId,
        tenantId: tenantId,
        newStatus: status,
        timestamp: new Date().toISOString(),
        clientData: updatedClientData
      })
    });
  }
  
  res.json({ success: true });
});
```

### Exemplo 3: Compartilhar Supabase

```sql
-- Criar view unificada no Supabase
CREATE VIEW unified_client_data AS
SELECT 
  d.tenant_id,
  d.telefone,
  d.nome_completo,
  d.email_principal,
  d.status_atendimento,
  t.board_id,
  t.card_id,
  t.card_url,
  n.page_id,
  n.page_url
FROM dashboard_completo_v5 d
LEFT JOIN trello_cards t ON t.client_phone = d.telefone
LEFT JOIN notion_pages n ON n.client_email = d.email_principal
WHERE d.tenant_id = 'tenant_a';
```

---

**Última atualização:** 04/10/2025  
**Versão:** 1.0.0
