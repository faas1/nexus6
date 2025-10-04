// Script de debugging para investigar problema do Supabase
import crypto from 'crypto';
import fs from 'fs';
import { createClient } from '@supabase/supabase-js';

// Função de descriptografia (copiada do credentialsManager.ts)
function getEncryptionKey() {
  const keyBase64 = process.env.CREDENTIALS_ENCRYPTION_KEY_BASE64;
  
  if (!keyBase64) {
    console.warn('AVISO: Usando chave padrão para desenvolvimento. NÃO USE EM PRODUÇÃO!');
    return Buffer.from('dev-key-only-32-bytes-long-12345', 'utf8').subarray(0, 32);
  }
  
  try {
    const key = Buffer.from(keyBase64, 'base64');
    if (key.length !== 32) {
      throw new Error(`Chave de criptografia deve ter 32 bytes, mas tem ${key.length}`);
    }
    return key;
  } catch (error) {
    throw new Error('CREDENTIALS_ENCRYPTION_KEY_BASE64 deve ser uma chave base64 válida de 32 bytes');
  }
}

function decrypt(text) {
  const ENCRYPTION_KEY = getEncryptionKey();
  const parts = text.split(':');
  if (parts.length !== 3) {
    throw new Error('Formato de dados criptografados inválido');
  }
  
  const iv = Buffer.from(parts[0], 'hex');
  const authTag = Buffer.from(parts[1], 'hex');
  const encrypted = parts[2];
  
  const decipher = crypto.createDecipheriv('aes-256-gcm', ENCRYPTION_KEY, iv);
  decipher.setAuthTag(authTag);
  
  let decrypted = decipher.update(encrypted, 'hex', 'utf8');
  decrypted += decipher.final('utf8');
  
  return decrypted;
}

// Função principal de debugging
async function debugSupabase() {
  try {
    console.log('🔍 ANÁLISE EXAUSTIVA DO SUPABASE');
    console.log('='.repeat(50));
    
    // 1. Carregar credenciais
    console.log('1️⃣ Carregando credenciais...');
    const credentialsData = JSON.parse(fs.readFileSync('data/credentials.json', 'utf8'));
    const clientId = '1';
    
    if (!credentialsData[clientId] || !credentialsData[clientId].supabase) {
      throw new Error('Credenciais do Supabase não encontradas para cliente 1');
    }
    
    const encryptedCredentials = credentialsData[clientId].supabase;
    const credentials = JSON.parse(decrypt(encryptedCredentials));
    
    console.log('✅ Credenciais carregadas com sucesso');
    console.log('   URL:', credentials.url ? 'PRESENTE' : 'AUSENTE');
    console.log('   Raw credentials:', credentials);
    console.log('   Anon Key (anon_key):', credentials.anon_key ? 'PRESENTE' : 'AUSENTE');
    console.log('   Anon Key (anonKey):', credentials.anonKey ? 'PRESENTE' : 'AUSENTE');
    
    // 2. Testar conexão
    console.log('\n2️⃣ Testando conexão com Supabase...');
    const supabase = createClient(credentials.url, credentials.anon_key);
    
    // 3. Verificar estrutura da tabela dashboard_completo_v5
    console.log('\n3️⃣ Verificando estrutura da tabela/view dashboard_completo_v5...');
    
    try {
      const { data: tables, error: tablesError } = await supabase
        .from('information_schema.tables')
        .select('table_name, table_type')
        .eq('table_schema', 'public')
        .like('table_name', '%dashboard_completo%');
        
      if (tablesError) {
        console.log('❌ Erro ao consultar tables:', tablesError);
      } else {
        console.log('📋 Tabelas/Views encontradas:', tables);
      }
    } catch (e) {
      console.log('❌ Erro na consulta de tabelas:', e.message);
    }
    
    // 4. Verificar colunas da view
    console.log('\n4️⃣ Verificando colunas da view dashboard_completo_v5...');
    
    try {
      const { data: columns, error: columnsError } = await supabase
        .from('information_schema.columns')
        .select('column_name, data_type, is_nullable')
        .eq('table_schema', 'public')
        .eq('table_name', 'dashboard_completo_v5')
        .order('ordinal_position');
        
      if (columnsError) {
        console.log('❌ Erro ao consultar colunas:', columnsError);
      } else {
        console.log('📊 Colunas encontradas:');
        columns?.forEach(col => {
          console.log(`   - ${col.column_name} (${col.data_type})${col.column_name === 'tenant_id' ? ' 🎯' : ''}`);
        });
        
        const hasTenantId = columns?.some(col => col.column_name === 'tenant_id');
        console.log(`\n   ${hasTenantId ? '✅' : '❌'} Coluna tenant_id ${hasTenantId ? 'PRESENTE' : 'AUSENTE'}`);
      }
    } catch (e) {
      console.log('❌ Erro na consulta de colunas:', e.message);
    }
    
    // 5. Testar consulta básica
    console.log('\n5️⃣ Testando consulta básica na view...');
    
    try {
      const { data, error, count } = await supabase
        .from('dashboard_completo_v5')
        .select('*', { count: 'exact', head: true });
        
      if (error) {
        console.log('❌ Erro na consulta básica:', error);
      } else {
        console.log(`✅ Consulta básica bem-sucedida. Total de registros: ${count}`);
      }
    } catch (e) {
      console.log('❌ Erro na consulta básica:', e.message);
    }
    
    // 6. Testar consulta com tenant_id
    console.log('\n6️⃣ Testando consulta com filtro tenant_id...');
    
    try {
      const { data, error } = await supabase
        .from('dashboard_completo_v5')
        .select('*')
        .eq('tenant_id', 'tenant_a')
        .limit(1);
        
      if (error) {
        console.log('❌ Erro na consulta com tenant_id:', error);
      } else {
        console.log(`✅ Consulta com tenant_id bem-sucedida. Registros encontrados: ${data?.length || 0}`);
        if (data && data.length > 0) {
          console.log('📋 Exemplo de dados:', data[0]);
        }
      }
    } catch (e) {
      console.log('❌ Erro na consulta com tenant_id:', e.message);
    }
    
    // 7. Listar todas as views
    console.log('\n7️⃣ Listando todas as views dashboard...');
    
    try {
      const { data: views, error: viewsError } = await supabase
        .from('information_schema.views')
        .select('table_name, view_definition')
        .eq('table_schema', 'public')
        .like('table_name', '%dashboard%');
        
      if (viewsError) {
        console.log('❌ Erro ao consultar views:', viewsError);
      } else {
        console.log('📋 Views encontradas:', views?.map(v => v.table_name));
      }
    } catch (e) {
      console.log('❌ Erro na consulta de views:', e.message);
    }
    
    console.log('\n' + '='.repeat(50));
    console.log('🏁 ANÁLISE CONCLUÍDA');
    
  } catch (error) {
    console.error('💥 ERRO CRÍTICO:', error);
  }
}

// Executar análise
debugSupabase().then(() => {
  console.log('\n✅ Script de debugging concluído');
  process.exit(0);
}).catch((error) => {
  console.error('💥 Erro fatal:', error);
  process.exit(1);
});