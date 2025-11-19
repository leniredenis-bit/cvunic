import { z } from 'zod';

// Schema de validação das variáveis de ambiente
const envSchema = z.object({
  // Node
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.string().transform(Number).default('3000'),
  
  // Database
  DATABASE_URL: z.string().url('DATABASE_URL deve ser uma URL válida'),
  
  // Redis
  REDIS_URL: z.string().url('REDIS_URL deve ser uma URL válida').optional(),
  
  // JWT
  JWT_SECRET: z.string().min(32, 'JWT_SECRET deve ter pelo menos 32 caracteres'),
  JWT_EXPIRES_IN: z.string().default('7d'),
  
  // CORS
  CORS_ORIGIN: z.string().default('http://localhost:8080'),
});

export function validateEnv() {
  try {
    const env = envSchema.parse(process.env);
    console.log('✅ Variáveis de ambiente validadas com sucesso');
    return env;
  } catch (error) {
    console.error('❌ Erro na validação das variáveis de ambiente:');
    
    if (error instanceof z.ZodError) {
      error.errors.forEach((err) => {
        console.error(`  - ${err.path.join('.')}: ${err.message}`);
      });
    }
    
    console.error('\n💡 Verifique seu arquivo .env');
    process.exit(1);
  }
}
