-- Script SQL para criar a tabela dashboard_completo_v5 no Supabase
-- Execute este script no SQL Editor do seu Supabase

-- 1. Criar a tabela dashboard_completo_v5
CREATE TABLE IF NOT EXISTS public.dashboard_completo_v5 (
    tenant_id TEXT NOT NULL,
    telefone TEXT NOT NULL,
    nome_completo TEXT NOT NULL,
    email_principal TEXT NOT NULL,
    status_atendimento TEXT NOT NULL,
    setor_atual TEXT,
    ativo BOOLEAN,
    tipo_reuniao_atual TEXT,
    primeiro_contato TIMESTAMPTZ NOT NULL,
    ultimo_contato TIMESTAMPTZ NOT NULL,
    total_registros INTEGER NOT NULL DEFAULT 0,
    registros_dados_cliente INTEGER NOT NULL DEFAULT 0,
    total_mensagens_chat INTEGER NOT NULL DEFAULT 0,
    total_transcricoes INTEGER NOT NULL DEFAULT 0,
    fontes_dados INTEGER NOT NULL DEFAULT 0,
    tem_dados_cliente BOOLEAN NOT NULL DEFAULT false,
    tem_historico_chat BOOLEAN NOT NULL DEFAULT false,
    tem_transcricoes BOOLEAN NOT NULL DEFAULT false,
    ultima_atividade TIMESTAMPTZ NOT NULL,
    id_reuniao_atual TEXT,
    ultima_transcricao TIMESTAMPTZ NOT NULL,
    mensagens_cliente TEXT NOT NULL,
    mensagens_agente TEXT NOT NULL,
    todas_mensagens_chat TEXT,
    primeira_mensagem TEXT,
    ultima_mensagem TEXT,
    ultima_transcricao_completa TEXT,
    ultimo_resumo_estruturado TEXT,
    
    -- Chave primária composta
    PRIMARY KEY (tenant_id, telefone)
);

-- 2. Criar índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_dashboard_tenant_ultimo_contato 
ON public.dashboard_completo_v5 (tenant_id, ultimo_contato DESC);

CREATE INDEX IF NOT EXISTS idx_dashboard_tenant_status 
ON public.dashboard_completo_v5 (tenant_id, status_atendimento);

-- 3. Inserir dados de exemplo para o tenant_a (cliente 1)
INSERT INTO public.dashboard_completo_v5 (
    tenant_id,
    telefone,
    nome_completo,
    email_principal,
    status_atendimento,
    setor_atual,
    ativo,
    tipo_reuniao_atual,
    primeiro_contato,
    ultimo_contato,
    total_registros,
    registros_dados_cliente,
    total_mensagens_chat,
    total_transcricoes,
    fontes_dados,
    tem_dados_cliente,
    tem_historico_chat,
    tem_transcricoes,
    ultima_atividade,
    id_reuniao_atual,
    ultima_transcricao,
    mensagens_cliente,
    mensagens_agente
) VALUES 
(
    'tenant_a',
    '553172380072@s.whatsapp.net',
    'João Silva - Cliente Real',
    'joao.silva@empresa.com',
    'active',
    'vendas',
    true,
    'online',
    '2025-09-25 10:00:00+00',
    '2025-09-26 15:30:00+00',
    25,
    5,
    18,
    7,
    4,
    true,
    true,
    true,
    '2025-09-26 15:30:00+00',
    'meet123456789',
    '2025-09-26 15:30:00+00',
    'Gostaria de agendar uma reunião para discutir a proposta comercial. Quando seria possível?',
    'Perfeito! Vou verificar a agenda e te envio algumas opções de horário. Que tal amanhã às 14h?'
),
(
    'tenant_a',
    '5511987654321@s.whatsapp.net',
    'Maria Santos - Cliente Real',
    'maria.santos@gmail.com',
    'pause',
    'suporte',
    true,
    'presencial',
    '2025-09-20 14:15:00+00',
    '2025-09-26 12:00:00+00',
    15,
    3,
    12,
    4,
    3,
    true,
    true,
    true,
    '2025-09-26 12:00:00+00',
    'call987654321',
    '2025-09-26 12:00:00+00',
    'Preciso de suporte técnico para resolver um problema no sistema. É urgente.',
    'Entendi a urgência. Vou agendar um técnico para ir até sua empresa hoje mesmo.'
),
(
    'tenant_a',
    '5521999123456@s.whatsapp.net',
    'Pedro Costa - Cliente Real',
    'pedro.costa@empresa.net',
    'completed',
    'financeiro',
    false,
    null,
    '2025-09-15 09:30:00+00',
    '2025-09-25 16:45:00+00',
    8,
    2,
    6,
    1,
    2,
    true,
    true,
    false,
    '2025-09-25 16:45:00+00',
    null,
    '2025-09-25 16:45:00+00',
    'Obrigado pelo atendimento! O contrato foi assinado e está tudo certo.',
    'Excelente! Obrigado pela confiança. Em breve você receberá todos os documentos por email.'
);

-- 4. Configurar Row Level Security (RLS) para segurança
ALTER TABLE public.dashboard_completo_v5 ENABLE ROW LEVEL SECURITY;

-- 5. Criar política para permitir todas as operações (ajuste conforme sua necessidade)
DROP POLICY IF EXISTS "Allow all for authenticated users" ON public.dashboard_completo_v5;
CREATE POLICY "Allow all for authenticated users" 
ON public.dashboard_completo_v5 
FOR ALL 
TO authenticated 
USING (true);

-- 6. Permitir acesso anônimo se necessário (ajuste conforme sua configuração)
DROP POLICY IF EXISTS "Allow all for anon users" ON public.dashboard_completo_v5;
CREATE POLICY "Allow all for anon users" 
ON public.dashboard_completo_v5 
FOR ALL 
TO anon 
USING (true);

-- Script concluído!
-- Execute este script completo no SQL Editor do seu Supabase
-- Após executar, os dados reais aparecerão no seu dashboard