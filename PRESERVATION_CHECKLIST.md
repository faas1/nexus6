# Lista de Verificação de Preservação - ExecutiveAI Pro

## ⚠️ ATENÇÃO: PRESERVAR 100% DOS ARQUIVOS

Este checklist garante que TODOS os arquivos do projeto sejam preservados durante a integração com outro sistema (Trello+Notion clone).

---

## 📋 Checklist de Pré-Integração

### ✅ Backup Obrigatório

```bash
# 1. Criar backup completo do projeto
cp -r . ../executiveai_backup_$(date +%Y%m%d_%H%M%S)

# 2. Backup específico de dados críticos
cp -r data data_backup_$(date +%Y%m%d_%H%M%S)

# 3. Commit atual no Git
git add .
git commit -m "BACKUP: Antes de integração com Trello+Notion - $(date)"

# 4. Criar checkpoint no Replit
# Interface: Tools > Checkpoints > Create Checkpoint
# Nome sugerido: "Pre-Integration Backup"
```

### ✅ Verificação de Arquivos Críticos

Todos estes arquivos devem existir e NÃO podem ser deletados:

#### Configuração Raiz (12 arquivos)
- [ ] `.replit` - Configuração Replit **[CRÍTICO]**
- [ ] `package.json` - Dependências NPM **[CRÍTICO]**
- [ ] `package-lock.json` - Lock de versões **[CRÍTICO]**
- [ ] `vite.config.js` - Config Vite **[CRÍTICO]**
- [ ] `tsconfig.json` - TypeScript config **[CRÍTICO]**
- [ ] `tsconfig.app.json` - TypeScript app **[CRÍTICO]**
- [ ] `tsconfig.node.json` - TypeScript node **[CRÍTICO]**
- [ ] `tailwind.config.ts` - Tailwind CSS **[CRÍTICO]**
- [ ] `postcss.config.js` - PostCSS **[CRÍTICO]**
- [ ] `eslint.config.js` - ESLint **[CRÍTICO]**
- [ ] `index.html` - HTML raiz **[CRÍTICO]**
- [ ] `.gitignore` - Git ignore

#### Backend - /server (12 arquivos)
- [ ] `server/index.ts` - Servidor principal **[CRÍTICO]**
- [ ] `server/routes/auth.ts` - Autenticação **[CRÍTICO]**
- [ ] `server/routes/dashboard.ts` - Dashboard **[CRÍTICO]**
- [ ] `server/routes/credentials.ts` - Credenciais **[CRÍTICO]**
- [ ] `server/routes/automation.ts` - Automação **[CRÍTICO]**
- [ ] `server/middleware/auth.ts` - Middleware auth **[CRÍTICO]**
- [ ] `server/lib/supabase.ts` - Supabase base **[CRÍTICO]**
- [ ] `server/lib/dynamicSupabase.ts` - Supabase dinâmico **[CRÍTICO]**
- [ ] `server/lib/credentialsManager.ts` - Gerenciador credenciais **[CRÍTICO]**
- [ ] `server/lib/clientMonitor.ts` - Monitor clientes **[CRÍTICO]**
- [ ] `server/lib/automationManager.ts` - Gerenciador automação **[CRÍTICO]**
- [ ] `server/lib/automationLogger.ts` - Logger automação **[CRÍTICO]**

#### Frontend - /src (10+ arquivos principais)
- [ ] `src/main.tsx` - Entry point **[CRÍTICO]**
- [ ] `src/App.tsx` - Router **[CRÍTICO]**
- [ ] `src/index.css` - Estilos globais **[CRÍTICO]**
- [ ] `src/contexts/AuthContext.tsx` - Auth context **[CRÍTICO]**
- [ ] `src/lib/queryClient.ts` - React Query **[CRÍTICO]**
- [ ] `src/components/PageShell.tsx` - Layout wrapper **[CRÍTICO]**
- [ ] `src/pages/Dashboard.tsx` - Dashboard page **[CRÍTICO]**
- [ ] `src/pages/ClientPage.tsx` - Clientes page **[CRÍTICO]**
- [ ] `src/pages/CalendarPage.tsx` - Calendário page **[CRÍTICO]**
- [ ] `src/pages/SettingsPage.tsx` - Settings page **[CRÍTICO]**

#### Dados Persistentes - /data (4 arquivos)
- [ ] `data/credentials.json` - Credenciais **[CRÍTICO - SENSÍVEL]**
- [ ] `data/automation_state.json` - Estado automação **[CRÍTICO]**
- [ ] `data/event_idempotency.json` - Cache eventos **[IMPORTANTE]**
- [ ] `data/automation.log` - Logs **[INFORMATIVO]**

#### Documentação (7 arquivos)
- [ ] `README.md` - Documentação principal
- [ ] `INTEGRATION_GUIDE.md` - Guia de integração **[NOVO]**
- [ ] `DATA_ARCHITECTURE.md` - Arquitetura de dados **[NOVO]**
- [ ] `COMPONENTS_MAP.md` - Mapa de componentes **[NOVO]**
- [ ] `PRESERVATION_CHECKLIST.md` - Este arquivo **[NOVO]**
- [ ] `GOOGLE_CALENDAR_SETUP.md` - Setup Google Calendar
- [ ] `replit.md` - Memória do projeto **[CRÍTICO]**

---

## 🔒 Arquivos que NÃO Devem Estar no Git

Verificar que estes arquivos estão em `.gitignore`:

- [ ] `node_modules/` - Dependências (recriar com `npm install`)
- [ ] `dist/` - Build (recriar com `npm run build`)
- [ ] `.env` - Variáveis de ambiente locais
- [ ] `.env.local` - Variáveis locais
- [ ] `data/credentials.json` - **SENSÍVEL** (backup manual necessário)
- [ ] `data/automation.log` - Logs podem ser grandes

---

## 🔗 Estratégias de Integração (Preservando Tudo)

### Opção 1: API REST (Recomendado - Zero Impacto)
**Preservação:** ✅ 100%  
**Motivo:** Não modifica nenhum arquivo do ExecutiveAI

```bash
# Nenhuma mudança necessária no ExecutiveAI
# Outro sistema apenas consome a API
```

### Opção 2: Webhooks (Baixo Impacto)
**Preservação:** ✅ 99%  
**Arquivos Modificados:**
- `server/routes/dashboard.ts` - Adicionar notificações webhook
- Adicionar `WEBHOOK_URL` nas variáveis de ambiente

```bash
# Backup antes de modificar
git add .
git commit -m "Backup antes de adicionar webhooks"

# Modificar apenas server/routes/dashboard.ts
# Adicionar notificação webhook em endpoints PUT
```

### Opção 3: Banco Compartilhado (Médio Impacto)
**Preservação:** ✅ 95%  
**Mudanças:**
- Adicionar views SQL no Supabase (não afeta código)
- Possivelmente adicionar novos endpoints (novos arquivos)

```bash
# Criar novos arquivos em vez de modificar existentes
# server/routes/integration.ts (NOVO)
# src/pages/IntegrationDashboard.tsx (NOVO)
```

### Opção 4: SSE Real-time (Médio Impacto)
**Preservação:** ✅ 95%  
**Mudanças:**
- Adicionar novo endpoint SSE em `server/index.ts`
- Possivelmente novo React hook

```bash
# Adicionar código, não substituir
# Usar comentários para marcar adições:
// === INÍCIO: Integração Trello+Notion ===
// ... novo código ...
// === FIM: Integração Trello+Notion ===
```

---

## 📝 Protocolo de Modificação Segura

### Antes de Modificar Qualquer Arquivo:

1. **Backup do arquivo específico:**
```bash
cp server/routes/dashboard.ts server/routes/dashboard.ts.backup.$(date +%Y%m%d_%H%M%S)
```

2. **Ler arquivo completo:**
```bash
cat server/routes/dashboard.ts
# Entender o código existente
```

3. **Adicionar, não substituir:**
```typescript
// ✅ BOM: Adicionar nova funcionalidade
export function novaFuncaoIntegracao() {
  // novo código
}

// ❌ EVITAR: Substituir funcionalidade existente
// NÃO modificar funções que já funcionam
```

4. **Testar isoladamente:**
```bash
# Testar novo código sem afetar existente
npm run dev
# Verificar que tudo funciona
```

5. **Commit incremental:**
```bash
git add server/routes/dashboard.ts
git commit -m "feat: Adicionar webhook para integração Trello (preserva código existente)"
```

---

## 🚨 Regras de Ouro

### ❌ NUNCA FAZER:

1. **Deletar arquivos sem backup:**
```bash
# ❌ ERRADO
rm server/routes/dashboard.ts

# ✅ CORRETO
cp server/routes/dashboard.ts server/routes/dashboard.ts.backup
# Então modificar se necessário
```

2. **Substituir código funcional:**
```typescript
// ❌ ERRADO: Substituir função existente
function getDashboardData() {
  // código completamente novo
}

// ✅ CORRETO: Adicionar nova função
function getDashboardDataForTrello() {
  // novo código que usa getDashboardData()
  return getDashboardData();
}
```

3. **Modificar estrutura de dados sem migração:**
```typescript
// ❌ ERRADO: Mudar interface existente
interface DashboardCompleteV5 {
  telefone: number; // ← mudou de string para number
}

// ✅ CORRETO: Criar nova interface
interface DashboardCompleteV6 {
  telefone: number;
  // ... novos campos
}
```

4. **Modificar configurações críticas:**
```javascript
// ❌ EVITAR modificar:
// - vite.config.js (host, port, proxy)
// - .replit (deployment, workflows)
// - package.json (scripts principais)

// ✅ Se necessário, adicionar ao invés de modificar:
// Adicionar novo script, não mudar existente
```

### ✅ SEMPRE FAZER:

1. **Backup antes de tudo:**
```bash
# Backup completo
cp -r . ../backup_antes_integracao

# Backup de dados
cp -r data data_backup

# Git commit
git add . && git commit -m "Backup antes de integração"
```

2. **Criar novos arquivos em vez de modificar:**
```bash
# ✅ Criar novo arquivo de integração
touch server/routes/trello-integration.ts
touch src/pages/TrelloDashboard.tsx
```

3. **Usar comentários para marcar mudanças:**
```typescript
// === INTEGRAÇÃO TRELLO+NOTION: INÍCIO ===
// Adicionado em: 2025-10-04
// Autor: Integração
export function syncWithTrello() {
  // código novo
}
// === INTEGRAÇÃO TRELLO+NOTION: FIM ===
```

4. **Testar antes de commit:**
```bash
npm run dev
# Verificar que tudo funciona
npm run build
# Verificar que build funciona
```

5. **Documentar mudanças:**
```bash
# Adicionar em CHANGELOG.md ou replit.md
echo "## Integração Trello+Notion - $(date)" >> CHANGELOG.md
echo "- Adicionado endpoint /api/trello-sync" >> CHANGELOG.md
```

---

## 🔍 Verificação Pós-Integração

Após qualquer modificação, verificar:

### 1. Todos os arquivos originais existem:
```bash
# Listar arquivos críticos
ls -la server/routes/
ls -la server/lib/
ls -la src/pages/
ls -la data/

# Comparar com checklist acima
```

### 2. Dados preservados:
```bash
# Verificar tamanho dos arquivos
ls -lh data/credentials.json
ls -lh data/automation_state.json

# Verificar conteúdo (sem expor senhas)
echo "Credenciais existem: $([ -f data/credentials.json ] && echo 'SIM' || echo 'NÃO')"
echo "Estado existe: $([ -f data/automation_state.json ] && echo 'SIM' || echo 'NÃO')"
```

### 3. Servidor funciona:
```bash
# Testar backend
curl http://localhost:3001/health
# Deve retornar: {"status":"OK","timestamp":"..."}

# Testar autenticação
curl -X POST http://localhost:3001/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@empresa.com","password":"123456"}'
# Deve retornar token JWT
```

### 4. Frontend funciona:
```bash
# Build deve funcionar
npm run build
# Verificar dist/

# Dev deve funcionar
npm run dev
# Abrir http://localhost:5000
```

### 5. Automação funciona:
```bash
# Verificar logs
tail -f data/automation.log

# Verificar estado
cat data/automation_state.json | grep -i "isRunning"
# Deve mostrar: "isRunning": true
```

---

## 📊 Relatório de Preservação

### Template de Relatório

Após integração, gerar relatório:

```markdown
# Relatório de Preservação - Integração ExecutiveAI + Trello+Notion
Data: $(date)

## Arquivos Verificados
- [ ] Configuração raiz: 12/12 arquivos ✅
- [ ] Backend: 12/12 arquivos ✅
- [ ] Frontend: 10/10 arquivos principais ✅
- [ ] Dados: 4/4 arquivos ✅
- [ ] Documentação: 7/7 arquivos ✅

## Mudanças Realizadas
- Arquivos adicionados: X
- Arquivos modificados: Y
- Arquivos deletados: 0 (DEVE SER ZERO)

## Backup Criado
- Local: ../executiveai_backup_YYYYMMDD_HHMMSS
- Git commit: [hash]
- Replit checkpoint: "Pre-Integration Backup"

## Testes Realizados
- [ ] Backend health check ✅
- [ ] Autenticação funciona ✅
- [ ] Dashboard carrega ✅
- [ ] Clientes listam ✅
- [ ] Calendário funciona ✅
- [ ] Automação roda ✅
- [ ] Integração funciona ✅

## Status Final
✅ SUCESSO - Todos os arquivos preservados
❌ PROBLEMA - [descrever]
```

---

## 🆘 Recuperação de Emergência

Se algo der errado:

### Opção 1: Restaurar do Git
```bash
# Ver commits recentes
git log --oneline -5

# Voltar para commit anterior
git reset --hard [hash_do_commit_backup]

# Forçar push se necessário (cuidado!)
git push --force
```

### Opção 2: Restaurar do Backup Manual
```bash
# Listar backups
ls -la ../executiveai_backup_*

# Restaurar backup mais recente
cp -r ../executiveai_backup_YYYYMMDD_HHMMSS/* .

# Reinstalar dependências
npm install

# Reiniciar
npm run dev
```

### Opção 3: Restaurar do Replit Checkpoint
```
1. Abrir Replit
2. Tools > Checkpoints
3. Selecionar "Pre-Integration Backup"
4. Clicar "Restore"
```

### Opção 4: Restaurar Dados Específicos
```bash
# Restaurar apenas credenciais
cp data_backup/credentials.json data/

# Restaurar apenas estado
cp data_backup/automation_state.json data/

# Reiniciar servidor
npm run dev
```

---

## ✅ Checklist Final de Validação

Antes de considerar integração completa:

- [ ] Todos os 12 arquivos de config raiz existem
- [ ] Todos os 12 arquivos de backend existem
- [ ] Todos os arquivos principais de frontend existem
- [ ] Todos os 4 arquivos de dados existem
- [ ] Backup completo criado e testado
- [ ] Git commit com tag de backup criado
- [ ] Replit checkpoint criado
- [ ] Servidor backend funciona (health check)
- [ ] Autenticação funciona (login)
- [ ] Dashboard carrega dados
- [ ] Clientes listam corretamente
- [ ] Calendário mostra eventos
- [ ] Automação está rodando
- [ ] Nova integração funciona
- [ ] Não há erros no console
- [ ] Build de produção funciona
- [ ] Deploy funciona (se aplicável)
- [ ] Relatório de preservação gerado

**Status Final:** [ ] APROVADO  [ ] NECESSITA CORREÇÃO

---

## 📞 Contatos de Suporte

Se houver dúvida sobre preservação de arquivos:

1. Consultar `INTEGRATION_GUIDE.md` - Documentação técnica completa
2. Consultar `DATA_ARCHITECTURE.md` - Arquitetura de dados
3. Consultar `COMPONENTS_MAP.md` - Mapa de componentes
4. Consultar `replit.md` - Histórico e contexto do projeto

**Regra de Ouro:** Na dúvida, NÃO deletar. Fazer backup e consultar documentação.

---

**Última atualização:** 04/10/2025  
**Versão:** 1.0.0  
**Crítico:** Este arquivo garante 100% de preservação durante integração
