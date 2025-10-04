-- Script para corrigir a view dashboard_completo_v5 e adicionar tenant_id
-- Execute este script no SQL Editor do seu Supabase

-- Transação para segurança
BEGIN;

-- 1. Renomear a view atual apenas se ainda não foi renomeada
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.views WHERE table_name = 'dashboard_completo_v5' AND table_schema = 'public') 
       AND NOT EXISTS (SELECT 1 FROM information_schema.views WHERE table_name = 'dashboard_completo_v5_base' AND table_schema = 'public') THEN
        ALTER VIEW public.dashboard_completo_v5 RENAME TO dashboard_completo_v5_base;
    END IF;
END $$;

-- 2. Criar/recriar a view com tenant_id
CREATE OR REPLACE VIEW public.dashboard_completo_v5 AS 
SELECT 
    'tenant_a'::text AS tenant_id,  -- Todos os dados serão marcados como tenant_a (cliente 1)
    v.*                              -- Todos os campos da view original
FROM public.dashboard_completo_v5_base v;

-- 3. Garantir permissões adequadas
GRANT SELECT ON public.dashboard_completo_v5 TO anon, authenticated;

-- Finalizar transação
COMMIT;

-- 4. Teste (opcional - descomente para verificar)
-- SELECT tenant_id, nome_completo, email_principal FROM public.dashboard_completo_v5 LIMIT 3;

-- PRONTO! 
-- ✅ Script é seguro e pode ser executado múltiplas vezes
-- ✅ Sua view original está preservada como dashboard_completo_v5_base
-- ✅ A nova view dashboard_completo_v5 tem a coluna tenant_id
-- ✅ Permissões configuradas corretamente
-- ✅ Todo o código da aplicação funcionará sem mudanças
-- ✅ Todos os seus dados reais (Ellen Viana, etc.) aparecerão no dashboard