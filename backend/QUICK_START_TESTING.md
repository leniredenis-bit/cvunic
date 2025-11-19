# 🚀 Setup Rápido - Testes Automatizados

## ⚠️ IMPORTANTE: Docker Required

Para executar os testes, você precisa ter **Docker Desktop** instalado.

### 📥 Instalar Docker

1. **Download Docker Desktop:**
   - Windows: https://www.docker.com/products/docker-desktop/
   - Instale e reinicie o computador

2. **Verificar instalação:**
   ```bash
   docker --version
   docker compose version
   ```

## 🎯 Quick Start (Após instalar Docker)

### 1. Iniciar Banco de Dados
```bash
# No diretório raiz do projeto
docker compose up -d
```

### 2. Criar Banco de Teste
```bash
# Conectar ao PostgreSQL
docker exec -it cvunic_postgres psql -U cvunic

# Criar banco de teste
CREATE DATABASE cvunic_test;
\q
```

### 3. Executar Migrations
```bash
cd backend
DATABASE_URL="postgresql://cvunic:cvunic123@localhost:5432/cvunic_test?schema=public" npx prisma migrate deploy
```

### 4. Rodar Testes
```bash
npm test
```

## 📋 Alternativa: Usar PostgreSQL Local

Se não quiser usar Docker, instale PostgreSQL localmente:

1. Download: https://www.postgresql.org/download/
2. Criar database: `createdb cvunic_test`
3. Atualizar `.env.test` com suas credenciais
4. Executar migrations e testes normalmente

## 📖 Guia Completo

Ver `TESTING_GUIDE.md` para documentação completa.
