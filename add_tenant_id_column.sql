-- Script para adicionar coluna tenant_id à tabela existente dashboard_completo_v5
-- Execute este script no SQL Editor do seu Supabase

-- 1. Adicionar a coluna tenant_id à tabela existente
ALTER TABLE public.dashboard_completo_v5 
ADD COLUMN IF NOT EXISTS tenant_id TEXT DEFAULT 'tenant_a';

-- 2. Atualizar todos os registros existentes para usar tenant_a (cliente 1)
UPDATE public.dashboard_completo_v5 
SET tenant_id = 'tenant_a' 
WHERE tenant_id IS NULL;

-- 3. Tornar a coluna obrigatória (não nula)
ALTER TABLE public.dashboard_completo_v5 
ALTER COLUMN tenant_id SET NOT NULL;

-- 4. Criar índice para melhor performance
CREATE INDEX IF NOT EXISTS idx_dashboard_tenant_ultimo_contato 
ON public.dashboard_completo_v5 (tenant_id, ultimo_contato DESC);

-- Pronto! Agora sua tabela tem a coluna tenant_id e todos os dados 
-- existentes foram marcados como tenant_a (cliente 1)