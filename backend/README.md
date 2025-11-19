# CVUNIC Backend - Guia de Início Rápido

## 🚀 Setup Inicial

### 1. Instalar Dependências
```bash
cd backend
npm install
```

### 2. Configurar Variáveis de Ambiente
```bash
cp .env.example .env
# Edite o arquivo .env com suas configurações
```

### 3. Iniciar Banco de Dados (Docker)
```bash
# Na raiz do projeto
docker-compose up -d
```

Isso vai iniciar:
- PostgreSQL (porta 5432)
- Redis (porta 6379)
- pgAdmin (porta 5050) - http://localhost:5050

### 4. Configurar Prisma
```bash
# Gerar cliente Prisma
npm run prisma:generate

# Executar migrations
npm run prisma:migrate

# (Opcional) Abrir Prisma Studio
npm run prisma:studio
```

### 5. Iniciar Servidor
```bash
# Modo desenvolvimento (com auto-reload)
npm run dev

# Modo produção
npm start
```

O servidor estará rodando em: **http://localhost:3000**

---

## 📡 Endpoints Disponíveis

### Autenticação

#### POST /api/auth/register
Cadastro de novo usuário
```json
{
  "email": "user@example.com",
  "password": "senha123456",
  "name": "João Silva",
  "slug": "joao-silva"
}
```

#### POST /api/auth/login
Login
```json
{
  "email": "user@example.com",
  "password": "senha123456"
}
```

#### GET /api/auth/me
Retorna dados do usuário autenticado (requer token)

#### POST /api/auth/logout
Logout (requer token)

### Usuários

#### GET /api/users/profile
Retorna perfil completo (requer token)

#### PUT /api/users/profile
Atualiza perfil (requer token)

### Currículo

#### GET /api/resume/:slug
Retorna currículo público em formato JSON Resume
- Exemplo: http://localhost:3000/api/resume/joao-silva

---

## 🧪 Testar API

### Com cURL
```bash
# Cadastro
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "teste@cvunic.com",
    "password": "senha123456",
    "name": "Teste User",
    "slug": "teste-user"
  }'

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "teste@cvunic.com",
    "password": "senha123456"
  }'
```

### Com Thunder Client (VS Code)
1. Instale a extensão Thunder Client
2. Importe a collection (será criada em breve)

---

## 🛠️ Comandos Úteis

```bash
# Prisma
npm run prisma:generate   # Gerar cliente
npm run prisma:migrate    # Criar/aplicar migrations
npm run prisma:studio     # Interface visual do banco
npm run prisma:seed       # Popular banco (quando implementado)

# Desenvolvimento
npm run dev               # Servidor com auto-reload
npm start                 # Servidor produção

# Docker
docker-compose up -d      # Iniciar serviços
docker-compose down       # Parar serviços
docker-compose logs -f    # Ver logs
```

---

## ✅ Checklist de Verificação

- [ ] Docker instalado e rodando
- [ ] Node.js 18+ instalado
- [ ] Dependências instaladas (`npm install`)
- [ ] Arquivo `.env` configurado
- [ ] Banco de dados rodando (`docker-compose up -d`)
- [ ] Migrations executadas (`npm run prisma:migrate`)
- [ ] Servidor iniciado (`npm run dev`)
- [ ] Endpoint raiz responde: http://localhost:3000
- [ ] Cadastro funcionando: POST /api/auth/register
- [ ] Login funcionando: POST /api/auth/login

---

## 🐛 Troubleshooting

### Erro: "Can't reach database server"
- Verifique se o Docker está rodando
- Execute: `docker-compose up -d`
- Verifique a porta 5432: `netstat -an | findstr 5432`

### Erro: "Port 3000 already in use"
- Altere a porta no arquivo `.env`: `PORT=3001`
- Ou pare o processo: `taskkill /F /IM node.exe`

### Prisma não conecta
- Verifique a `DATABASE_URL` no `.env`
- Execute: `npm run prisma:generate`

---

## 📚 Próximos Passos

1. ✅ Backend básico funcionando
2. ⏳ Implementar frontend Flutter Web
3. ⏳ Adicionar validação de email
4. ⏳ Implementar upload de imagens
5. ⏳ Criar endpoints de experiência/educação
6. ⏳ Implementar exportação PDF
7. ⏳ Integração com LinkedIn/GitHub
8. ⏳ IA para otimização de perfis

---

> **Status Atual:** Backend MVP funcional com autenticação, perfil e currículo público ✅
