# 🧪 Guia de Testes Automatizados - CVUNIC

## 📋 Pré-requisitos

### 1. Iniciar o Docker (Banco de Dados)
```bash
# No diretório raiz do projeto
docker-compose up -d

# Verificar se os containers estão rodando
docker ps
```

Você deve ver 3 containers rodando:
- `cvunic_postgres` (porta 5432)
- `cvunic_redis` (porta 6379)
- `cvunic_pgadmin` (porta 5050)

### 2. Criar Banco de Dados de Teste
```bash
# Conectar ao container PostgreSQL
docker exec -it cvunic_postgres psql -U cvunic

# Dentro do psql, criar banco de teste
CREATE DATABASE cvunic_test;

# Sair do psql
\q
```

### 3. Configurar Variáveis de Ambiente
O arquivo `.env.test` já está configurado em `backend/.env.test`:
```env
NODE_ENV=test
PORT=3001
DATABASE_URL="postgresql://cvunic:cvunic123@localhost:5432/cvunic_test?schema=public"
JWT_SECRET="test-secret-key-super-secure-for-testing-only"
JWT_EXPIRES_IN="1h"
CORS_ORIGIN="http://localhost:8080"
API_VERSION="v1"
```

### 4. Executar Migrations no Banco de Teste
```bash
cd backend

# Gerar Prisma Client
npm run prisma:generate

# Executar migrations no banco de teste
DATABASE_URL="postgresql://cvunic:cvunic123@localhost:5432/cvunic_test?schema=public" npx prisma migrate deploy
```

## 🚀 Executar Testes

### Todos os Testes
```bash
cd backend
npm test
```

### Testes com Watch Mode (re-executa ao salvar)
```bash
npm run test:watch
```

### Testes com Coverage (cobertura de código)
```bash
npm run test:coverage
```

### Executar Teste Específico
```bash
# Apenas testes de autenticação
npm test -- tests/auth.routes.test.js

# Apenas testes de experiências
npm test -- tests/experience.routes.test.js
```

## 📊 Estrutura dos Testes

```
backend/
├── tests/
│   ├── setup.js                    # Configuração global dos testes
│   ├── auth.routes.test.js         # Testes de autenticação
│   ├── experience.routes.test.js   # Testes de experiências
│   ├── education.routes.test.js    # Testes de educação
│   ├── skill.routes.test.js        # Testes de skills
│   └── upload.routes.test.js       # Testes de upload
├── jest.config.js                  # Configuração do Jest
└── .env.test                       # Variáveis de ambiente para testes
```

## ✅ Testes Implementados

### 1. **Auth Routes** (`auth.routes.test.js`)
- ✅ POST /api/auth/register
  - Criar usuário com sucesso
  - Rejeitar email duplicado
  - Validar campos obrigatórios
  - Validar formato de email
  - Validar força da senha
  
- ✅ POST /api/auth/login
  - Login com credenciais válidas
  - Rejeitar email inválido
  - Rejeitar senha inválida
  - Validar campos obrigatórios
  
- ✅ GET /api/auth/me
  - Obter usuário com token válido
  - Rejeitar sem token
  - Rejeitar com token inválido
  
- ✅ POST /api/auth/logout
  - Logout com token válido
  - Rejeitar sem token

### 2. **Experience Routes** (`experience.routes.test.js`)
- ✅ POST /api/experiences
  - Criar experiência
  - Criar experiência atual (sem data fim)
  - Requer autenticação
  - Validar campos obrigatórios
  
- ✅ GET /api/experiences
  - Listar todas as experiências do usuário
  - Requer autenticação
  
- ✅ GET /api/experiences/:id
  - Obter experiência por ID
  - Retornar 404 para ID inexistente
  
- ✅ PUT /api/experiences/:id
  - Atualizar experiência
  - Não permitir atualizar experiência de outro usuário
  
- ✅ DELETE /api/experiences/:id
  - Deletar experiência
  - Retornar 404 para ID inexistente

### 3. **Education Routes** (TODO)
- POST /api/education
- GET /api/education
- GET /api/education/:id
- PUT /api/education/:id
- DELETE /api/education/:id

### 4. **Skill Routes** (TODO)
- POST /api/skills
- GET /api/skills
- GET /api/skills/:id
- PUT /api/skills/:id
- DELETE /api/skills/:id
- POST /api/skills/:id/endorse

### 5. **Upload Routes** (TODO)
- POST /api/upload/profile-photo
- DELETE /api/upload/profile-photo
- Validação de tipo de arquivo
- Validação de tamanho (5MB max)

## 🔧 Troubleshooting

### Erro: "Can't reach database server"
```bash
# Verificar se o Docker está rodando
docker ps

# Se não estiver, iniciar
docker-compose up -d

# Verificar logs
docker logs cvunic_postgres
```

### Erro: "EADDRINUSE: address already in use"
O servidor de desenvolvimento está rodando. Pare-o antes de executar os testes:
```bash
# Parar o servidor de dev
Ctrl + C (no terminal onde está rodando npm run dev)
```

### Erro: "Prisma Client not initialized"
```bash
# Regenerar Prisma Client
npm run prisma:generate
```

### Limpar Banco de Teste
```bash
# Conectar ao PostgreSQL
docker exec -it cvunic_postgres psql -U cvunic -d cvunic_test

# Dentro do psql
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
\q

# Executar migrations novamente
DATABASE_URL="postgresql://cvunic:cvunic123@localhost:5432/cvunic_test?schema=public" npx prisma migrate deploy
```

## 📈 Cobertura de Código

Após executar `npm run test:coverage`, você verá um relatório como:

```
---------------------|---------|----------|---------|---------|-------------------
File                 | % Stmts | % Branch | % Funcs | % Lines | Uncovered Line #s
---------------------|---------|----------|---------|---------|-------------------
All files            |   85.23 |    78.45 |   91.20 |   86.50 |
 src/routes          |   92.10 |    85.30 |   95.00 |   93.20 |
  auth.routes.js     |   95.50 |    90.00 |  100.00 |   96.00 | 45,67
  experience.routes  |   90.20 |    82.50 |   92.00 |   91.50 | 23,78,102
---------------------|---------|----------|---------|---------|-------------------
```

O relatório HTML completo fica em: `backend/coverage/lcov-report/index.html`

## 🎯 Boas Práticas

### 1. Organização dos Testes
```javascript
describe('Feature/Route Name', () => {
  // Setup before all tests
  beforeAll(async () => {
    // Preparar banco, autenticar, etc
  });

  // Cleanup after all tests
  afterAll(async () => {
    // Limpar banco, desconectar, etc
  });

  describe('Endpoint Name', () => {
    it('should do something successfully', async () => {
      // Arrange
      const data = { /* ... */ };
      
      // Act
      const response = await request(app)
        .post('/api/endpoint')
        .send(data);
      
      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('id');
    });
  });
});
```

### 2. Isolamento de Testes
- Cada teste deve ser independente
- Limpar dados entre test suites
- Não depender da ordem de execução

### 3. Nomenclatura Clara
```javascript
// ✅ BOM
it('should return 404 when experience does not exist', async () => {});

// ❌ RUIM
it('test 1', async () => {});
```

### 4. Testar Casos de Sucesso E Falha
```javascript
// Sucesso
it('should create user successfully', async () => {});

// Falhas
it('should not create user with duplicate email', async () => {});
it('should validate required fields', async () => {});
it('should validate email format', async () => {});
```

## 📚 Recursos

- [Jest Documentation](https://jestjs.io/)
- [Supertest Documentation](https://github.com/visionmedia/supertest)
- [Prisma Testing Guide](https://www.prisma.io/docs/guides/testing)
- [Testing Best Practices](https://github.com/goldbergyoni/javascript-testing-best-practices)

## 🚦 CI/CD Integration

Os testes serão executados automaticamente no GitHub Actions:

```yaml
# .github/workflows/ci.yml
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16-alpine
        env:
          POSTGRES_USER: cvunic
          POSTGRES_PASSWORD: cvunic123
          POSTGRES_DB: cvunic_test
        ports:
          - 5432:5432
    steps:
      - uses: actions/checkout@v3
      - name: Install dependencies
        run: npm install
      - name: Run migrations
        run: npx prisma migrate deploy
      - name: Run tests
        run: npm test
      - name: Upload coverage
        run: npm run test:coverage
```

---

**Data de Criação:** 19 de Novembro de 2025  
**Versão:** 1.0.0  
**Status:** 🚧 Em Desenvolvimento (2/6 test suites completas)
