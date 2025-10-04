# Mapa de Componentes - ExecutiveAI Pro

## 📦 Estrutura Completa do Projeto

### Visão Hierárquica

```
ExecutiveAI Pro/
├── 🔧 Configuração Raiz
├── 🗄️ Backend (Express + TypeScript)
├── 🎨 Frontend (React + TypeScript)
├── 📁 Dados Persistentes
└── 📚 Documentação
```

---

## 🔧 Arquivos de Configuração Raiz

### Críticos - NÃO DELETAR

| Arquivo | Função | Responsabilidade |
|---------|--------|------------------|
| `.replit` | Config Replit | Define módulos, deployment, workflows |
| `package.json` | Dependências NPM | Lista todas as dependências do projeto |
| `package-lock.json` | Lock de versões | Garante versões exatas das dependências |
| `vite.config.js` | Config Vite | Configura build, proxy, HMR, allowedHosts |
| `tsconfig.json` | TypeScript base | Configuração TypeScript global |
| `tsconfig.app.json` | TypeScript app | Config específica para aplicação |
| `tsconfig.node.json` | TypeScript node | Config específica para Node.js |
| `tailwind.config.ts` | Tailwind CSS | Config do Tailwind (tema, cores, plugins) |
| `postcss.config.js` | PostCSS | Processamento CSS (Tailwind + Autoprefixer) |
| `eslint.config.js` | ESLint | Regras de linting |
| `index.html` | HTML raiz | Entry point do Vite (React app) |

### Opcionais

| Arquivo | Função |
|---------|--------|
| `.gitignore` | Ignora node_modules, dist, .env |
| `replit.md` | Histórico e memória do projeto |
| `README.md` | Documentação do usuário |
| `INTEGRATION_GUIDE.md` | Guia técnico de integração |
| `DATA_ARCHITECTURE.md` | Arquitetura de dados |
| `COMPONENTS_MAP.md` | Este arquivo |

---

## 🗄️ Backend - Servidor Express

### Estrutura

```
server/
├── index.ts                 # Entry point do servidor
├── routes/                  # Rotas da API
│   ├── auth.ts             # Autenticação
│   ├── dashboard.ts        # Dashboard e clientes
│   ├── credentials.ts      # Gerenciamento de credenciais
│   └── automation.ts       # Automação
├── middleware/              # Middlewares
│   └── auth.ts             # Autenticação JWT
└── lib/                     # Bibliotecas utilitárias
    ├── supabase.ts         # Cliente Supabase base
    ├── dynamicSupabase.ts  # Cliente Supabase dinâmico
    ├── credentialsManager.ts # Gerenciamento de credenciais
    ├── clientMonitor.ts    # Monitor de clientes
    ├── automationManager.ts # Sistema de automação
    └── automationLogger.ts # Logger de automação
```

---

### 1. server/index.ts

**Responsabilidade:** Entry point do servidor Express

**Código Principal:**
```typescript
import express from 'express';
import cors from 'cors';
import { authRoutes } from './routes/auth.js';
import { dashboardRoutes } from './routes/dashboard.js';
import { credentialsRoutes } from './routes/credentials.js';
import { automationRoutes } from './routes/automation.js';
import { startAutomation } from './lib/automationManager.js';

const app = express();
const PORT = Number(process.env.PORT) || 
  (process.env.NODE_ENV === 'production' ? 3000 : 3001);

// CORS para Replit
const corsOptions = {
  origin: process.env.NODE_ENV === 'production' 
    ? process.env.FRONTEND_URL 
    : ['http://localhost:5000', /https:\/\/.*\.replit\.dev$/],
  credentials: true
};

app.use(cors(corsOptions));
app.use(express.json());

// Rotas da API
app.use('/auth', authRoutes);
app.use('/api', dashboardRoutes);
app.use('/api', automationRoutes);
app.use('/credentials', credentialsRoutes);

// Servir frontend em produção
if (process.env.NODE_ENV === 'production') {
  app.use(express.static(path.join(__dirname, '..', 'dist')));
  app.get('*', (req, res) => {
    res.sendFile(path.join(__dirname, '..', 'dist', 'index.html'));
  });
}

// Iniciar servidor e automação
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on http://0.0.0.0:${PORT}`);
  setTimeout(() => startAutomation(), 3000);
});
```

**Integrações:**
- ✅ CORS configurado para Replit
- ✅ Rotas montadas em `/auth`, `/api`, `/credentials`
- ✅ Serve frontend estático em produção
- ✅ Inicia sistema de automação

---

### 2. server/routes/auth.ts

**Responsabilidade:** Autenticação JWT e validação de token

**Endpoints:**
- `POST /auth/login` - Login e geração de JWT
- `GET /auth/validate` - Validação de token

**Funcionalidades:**
- ✅ Validação de email e senha com bcrypt
- ✅ Geração de JWT com { userId, email, clientId }
- ✅ Suporte a credenciais via env vars
- ✅ Token com expiração de 24h

**Dependências:**
- `bcryptjs` - Hash de senhas
- `jsonwebtoken` - Geração e validação JWT

**Usado por:**
- Frontend: `AuthContext.tsx`
- Middleware: `server/middleware/auth.ts`

---

### 3. server/routes/dashboard.ts

**Responsabilidade:** Endpoints principais de dados

**Endpoints:**
- `GET /api/dashboard-data` - Lista de clientes
- `GET /api/client/:clientId` - Detalhes do cliente
- `PUT /api/client/:clientId/status` - Atualizar status
- `GET /api/calendar-events` - Eventos do calendário
- `POST /api/create-calendar-event` - Criar evento
- `GET /api/test-connections` - Testar integrações
- `GET /api/check-new-clients` - Verificar novos clientes
- `GET /api/cache-stats` - Estatísticas de cache

**Funcionalidades:**
- ✅ Multi-tenancy (clientId → tenantId)
- ✅ Integração Supabase dinâmica
- ✅ Google Calendar API
- ✅ iCal feed support
- ✅ Fallback para mock data

**Dependências:**
- `server/lib/dynamicSupabase.ts`
- `server/lib/credentialsManager.ts`
- `server/lib/clientMonitor.ts`
- `googleapis`

---

### 4. server/routes/credentials.ts

**Responsabilidade:** CRUD de credenciais criptografadas

**Endpoints:**
- `PUT /credentials/:type` - Salvar credenciais
- `GET /credentials/:type` - Buscar credenciais
- `GET /credentials/` - Listar status
- `POST /credentials/test/:type` - Testar conexão

**Tipos Suportados:**
- `supabase`
- `google_calendar`
- `google_meet`
- `whatsapp`
- `evolution_api`
- `n8n`

**Funcionalidades:**
- ✅ Criptografia AES-256-GCM
- ✅ Persistência em `/data/credentials.json`
- ✅ Validação de credenciais por tipo
- ✅ Cache invalidation automático

**Dependências:**
- `server/lib/credentialsManager.ts`
- `server/lib/dynamicSupabase.ts`

---

### 5. server/routes/automation.ts

**Responsabilidade:** Status e logs da automação

**Endpoints:**
- `GET /api/automation/status` - Status atual
- `GET /api/automation/global-stats` - Stats globais (admin)
- `GET /api/automation/logs` - Logs recentes

**Funcionalidades:**
- ✅ Status em tempo real
- ✅ Estatísticas por cliente
- ✅ Controle de acesso (admin only)

**Dependências:**
- `server/lib/automationManager.ts`

---

### 6. server/middleware/auth.ts

**Responsabilidade:** Middleware de autenticação JWT

**Funções:**
```typescript
export const authenticateToken = (req, res, next) => {
  // Valida JWT e adiciona req.user
  const token = req.headers.authorization?.split(' ')[1];
  const decoded = jwt.verify(token, JWT_SECRET);
  req.user = { userId, email, clientId };
  next();
};

export const validateInput = (schema) => {
  // Valida body com Zod
  const result = schema.safeParse(req.body);
  // ... validação
};
```

**Usado por:**
- Todas as rotas protegidas (`/api/*`, `/credentials/*`)

---

### 7. server/lib/supabase.ts

**Responsabilidade:** Cliente Supabase base

**Funcionalidades:**
- ✅ Cliente Supabase com env vars
- ✅ Interface `DashboardCompleteV5`
- ✅ Função de teste de conexão

**Variáveis:**
- `REACT_APP_SUPABASE_URL`
- `REACT_APP_SUPABASE_ANON_KEY`

---

### 8. server/lib/dynamicSupabase.ts

**Responsabilidade:** Cliente Supabase dinâmico por cliente

**Funções:**
```typescript
getDynamicSupabaseClient(clientId: string)
// Retorna cliente Supabase baseado nas credenciais do cliente

testDynamicSupabaseConnection(clientId: string)
// Testa conexão

getDashboardDataFromSupabase(clientId: string, tenantId: string)
// Busca dados filtrados por tenant_id

clearSupabaseClientCache(clientId: string)
// Invalida cache quando credenciais mudam
```

**Cache:**
- Map<cacheKey, SupabaseClient>
- cacheKey = `${clientId}-${url}`

---

### 9. server/lib/credentialsManager.ts

**Responsabilidade:** Gerenciamento seguro de credenciais

**Funções:**
```typescript
encrypt(text: string): string
// Criptografa com AES-256-GCM

decrypt(text: string): string
// Descriptografa

saveCredentialsToFile(): boolean
// Persiste em /data/credentials.json

getSupabaseCredentials(clientId: string)
getGoogleCalendarCredentials(clientId: string)
getWhatsAppCredentials(clientId: string)
// Getters específicos por tipo
```

**Armazenamento:**
- Em memória: `Map<clientId, Map<type, encrypted>>`
- Persistência: `/data/credentials.json`

---

### 10. server/lib/clientMonitor.ts

**Responsabilidade:** Monitor e cache de clientes

**Funções:**
```typescript
detectNewClients(clientId: string, tenantId: string)
// Detecta novos clientes comparando com cache

processNewClients(newClients, clientId, tenantId)
// Processa novos clientes (cria eventos)

updateClientCache(clientId, tenantId, clients)
// Atualiza cache

getClientCache(clientId, tenantId)
// Obtém cache atual

isCacheValid(clientId, tenantId)
// Verifica se cache expirou

cleanExpiredCache()
// Limpa cache expirado
```

**Configuração:**
- Cache timeout: 5 minutos
- Polling interval: 30 segundos

---

### 11. server/lib/automationManager.ts

**Responsabilidade:** Sistema de automação de detecção

**Funções:**
```typescript
startAutomation()
// Inicia automação para todos os clientes

stopAutomation()
// Para automação

getAutomationStatus()
// Retorna status atual

executeClientAutomation(clientId, tenantId)
// Executa automação para um cliente
```

**Configuração (ENV):**
- `CLIENT_DETECTION_INTERVAL_MINUTES=2`
- `AUTOMATION_PROCESSING_ENABLED=true`
- `AUTOMATION_PERSIST_STATE=true`
- `AUTOMATION_MAX_RETRIES=3`

**Persistência:**
- `/data/automation_state.json`
- `/data/event_idempotency.json`

---

### 12. server/lib/automationLogger.ts

**Responsabilidade:** Sistema de logs da automação

**Funções:**
```typescript
automationLogger.info(clientId, tenantId, message, details)
automationLogger.warn(clientId, tenantId, message, details)
automationLogger.error(clientId, tenantId, message, details)
automationLogger.debug(clientId, tenantId, message, details)

readRecentLogs(limit?: number)
// Lê logs recentes
```

**Persistência:**
- `/data/automation.log`
- Rotação automática (10MB max)
- Mantém 5 arquivos históricos

---

## 🎨 Frontend - React App

### Estrutura

```
src/
├── main.tsx                # Entry point React
├── App.tsx                 # Router principal
├── index.css              # Estilos globais
├── contexts/
│   └── AuthContext.tsx    # Contexto de autenticação
├── pages/
│   ├── Dashboard.tsx      # Dashboard principal
│   ├── ClientPage.tsx     # Gestão de clientes
│   ├── CalendarPage.tsx   # Calendário
│   ├── AnalysisPage.tsx   # Análises
│   ├── SettingsPage.tsx   # Configurações
│   ├── ClientConfigPage.tsx # Config do cliente
│   └── NotFound.tsx       # 404
├── components/
│   ├── PageShell.tsx      # Layout wrapper
│   ├── HeaderNavigation.tsx # Header desktop
│   ├── MobileHeader.tsx   # Header mobile
│   ├── BottomNav.tsx      # Nav mobile
│   └── ui/                # shadcn/ui components
└── lib/
    └── queryClient.ts     # React Query config
```

---

### 1. src/main.tsx

**Responsabilidade:** Entry point do React

```typescript
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App.tsx';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
```

---

### 2. src/App.tsx

**Responsabilidade:** Router e providers principais

**Providers:**
- `QueryClientProvider` - React Query
- `BrowserRouter` - React Router
- `ThemeProvider` - next-themes (dark mode)
- `AuthProvider` - Autenticação
- `TooltipProvider` - Radix UI
- `Toaster` & `Sonner` - Notificações

**Rotas:**
- `/` → Redirect para `/dashboard`
- `/dashboard` → Dashboard
- `/analise` → Análises
- `/clients` → Lista de clientes
- `/clients/:clientId` → Detalhes do cliente
- `/calendar` → Calendário
- `/settings` → Configurações
- `/config` → Config avançada
- `*` → 404

---

### 3. src/contexts/AuthContext.tsx

**Responsabilidade:** Contexto global de autenticação

**Estado:**
```typescript
interface AuthContextType {
  user: User | null;
  client: Client | null;
  credentials: CredentialsStatus | null;
  token: string | null;
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  validateToken: () => Promise<boolean>;
  isLoading: boolean;
}
```

**Funcionalidades:**
- ✅ Auto-autenticação no mount
- ✅ Validação de token
- ✅ Persistência em localStorage
- ✅ Fallback para mock data

**Usado por:**
- Todas as páginas protegidas
- `PageShell.tsx`

---

### 4. src/pages/Dashboard.tsx

**Responsabilidade:** Dashboard principal

**Funcionalidades:**
- ✅ Resumo de métricas
- ✅ Status da automação
- ✅ Últimas atividades
- ✅ Gráficos de tendências

**Queries:**
- `useQuery({ queryKey: ['/api/dashboard-data'] })`
- `useQuery({ queryKey: ['/api/automation/status'] })`

---

### 5. src/pages/ClientPage.tsx

**Responsabilidade:** Gestão de clientes

**Funcionalidades:**
- ✅ Lista de clientes
- ✅ Filtros e busca
- ✅ Detalhes do cliente
- ✅ Atualização de status

**Queries:**
- `useQuery({ queryKey: ['/api/dashboard-data'] })`
- `useQuery({ queryKey: ['/api/client', clientId] })`

**Mutations:**
- `PUT /api/client/:id/status`

---

### 6. src/pages/CalendarPage.tsx

**Responsabilidade:** Calendário e eventos

**Funcionalidades:**
- ✅ Lista de eventos
- ✅ Criação de eventos
- ✅ Google Calendar embed
- ✅ Filtros por data/status

**Queries:**
- `useQuery({ queryKey: ['/api/calendar-events'] })`

**Mutations:**
- `POST /api/create-calendar-event`

---

### 7. src/pages/AnalysisPage.tsx

**Responsabilidade:** Análises e relatórios

**Funcionalidades:**
- ✅ Gráficos de conversão
- ✅ Análise de mensagens
- ✅ Métricas de atendimento
- ✅ Exportação de dados

---

### 8. src/pages/SettingsPage.tsx

**Responsabilidade:** Configurações do usuário

**Funcionalidades:**
- ✅ Perfil do usuário
- ✅ Informações da empresa
- ✅ Configurações do sistema
- ✅ Gerenciamento de integrações

**Mutations:**
- `PUT /credentials/:type`

---

### 9. src/components/PageShell.tsx

**Responsabilidade:** Layout wrapper com navegação

**Componentes:**
- Desktop: `HeaderNavigation`
- Mobile: `MobileHeader` + `BottomNav`

**Funcionalidades:**
- ✅ Navegação responsiva
- ✅ Sidebar (desktop)
- ✅ Bottom nav (mobile)

---

### 10. src/lib/queryClient.ts

**Responsabilidade:** Configuração React Query

```typescript
export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      queryFn: defaultQueryFn,  // Fetch com JWT automático
      staleTime: 60000,         // 1 minuto
      retry: 1
    }
  }
});

const defaultQueryFn = async ({ queryKey }) => {
  const url = queryKey[0];
  const token = localStorage.getItem('auth_token');
  
  const response = await fetch(`http://localhost:3001${url}`, {
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    }
  });
  
  if (!response.ok) throw new Error('Network error');
  return response.json();
};
```

---

## 📁 Dados Persistentes

### Diretório /data

| Arquivo | Função | Crítico | Formato |
|---------|--------|---------|---------|
| `credentials.json` | Credenciais criptografadas | ✅ SIM | JSON |
| `automation_state.json` | Estado da automação | ✅ SIM | JSON |
| `event_idempotency.json` | Cache de eventos | ⚠️ Importante | JSON |
| `automation.log` | Logs da automação | ℹ️ Info | Text |

**⚠️ BACKUP OBRIGATÓRIO:**
```bash
# Antes de qualquer mudança
cp -r data data_backup_$(date +%Y%m%d_%H%M%S)
```

---

## 🔗 Dependências Críticas

### Backend
- `express` - Framework web
- `cors` - CORS middleware
- `jsonwebtoken` - JWT auth
- `bcryptjs` - Hash de senhas
- `@supabase/supabase-js` - Cliente Supabase
- `googleapis` - Google Calendar API
- `node-ical` - iCal parser
- `tsx` - TypeScript executor

### Frontend
- `react` + `react-dom` - UI library
- `@tanstack/react-query` - Data fetching
- `react-router-dom` - Routing
- `@radix-ui/*` - UI primitives
- `tailwindcss` - CSS framework
- `next-themes` - Dark mode
- `react-hook-form` - Forms
- `zod` - Validation

### Build & Dev
- `vite` - Build tool
- `typescript` - Type safety
- `concurrently` - Run dev servers
- `eslint` - Linting

---

## 🚦 Pontos de Integração

### Para Integrar com Trello+Notion:

1. **API REST:**
   - Endpoints: `/api/dashboard-data`, `/api/client/:id`
   - Auth: JWT Bearer token
   - Multi-tenant: clientId → tenantId

2. **Webhooks:**
   - Adicionar `WEBHOOK_URL` em env vars
   - Notificar em mudanças de status

3. **Banco de Dados Compartilhado:**
   - Usar mesmo `tenant_id` em ambos sistemas
   - Views SQL unificadas

4. **SSE (Real-time):**
   - Endpoint `/api/events`
   - Server-Sent Events para updates

---

## ⚠️ Regras de Preservação

### NÃO DELETAR:
- ✅ Todo código em `/server` e `/src`
- ✅ Configurações em raiz (`.replit`, `package.json`, etc)
- ✅ Dados em `/data` (credenciais, estado)
- ✅ Documentação (`.md` files)

### Pode Deletar:
- ❌ `node_modules/` (reinstalar com `npm install`)
- ❌ `dist/` (rebuildar com `npm run build`)
- ❌ `.env` (recriar com secrets)

### Backup Antes de Mudanças:
```bash
# 1. Backup de dados
cp -r data data_backup

# 2. Git commit
git add .
git commit -m "Backup antes de integração"

# 3. Checkpoint no Replit
# (usar interface: Tools > Checkpoints)
```

---

**Última atualização:** 04/10/2025  
**Versão:** 1.0.0
