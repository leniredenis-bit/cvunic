# CVUNIC - Guia de Setup Rápido

Este guia mostrará como iniciar o projeto CVUNIC completo (backend + frontend) em minutos.

## 🚀 Setup Completo em 5 Passos

### 1️⃣ Instalar Dependências do Backend

```powershell
cd backend
npm install
```

### 2️⃣ Configurar Banco de Dados (Docker)

```powershell
# Iniciar PostgreSQL e Redis
docker-compose up -d

# Aguardar ~10 segundos para os serviços iniciarem
Start-Sleep -Seconds 10

# Criar banco de dados
npx prisma migrate dev --name init
```

### 3️⃣ Iniciar Backend

```powershell
# Ainda na pasta backend
npm run dev
```

✅ Backend rodando em: `http://localhost:3000`

---

### 4️⃣ Instalar Dependências do Frontend (Nova janela)

```powershell
cd frontend
flutter pub get
```

### 5️⃣ Iniciar Frontend

```powershell
# Ainda na pasta frontend
flutter run -d chrome
```

✅ Frontend rodando em: `http://localhost:xxxxx` (porta aleatória do Flutter)

---

## 🧪 Testando a Aplicação

### Fluxo de Registro:
1. Abra o navegador automaticamente pelo Flutter
2. Clique em **"Register"**
3. Preencha:
   - Nome: `Seu Nome`
   - Email: `seu@email.com`
   - Senha: `senha123` (mínimo 8 caracteres)
4. Clique em **"Create Account"**
5. ✅ Você será logado automaticamente

### Fluxo de Login:
1. Após logout, clique em **"Login"**
2. Digite email e senha
3. ✅ Acesse a Home

---

## 📁 Estrutura do Projeto

```
CVUNIC/
├── backend/           # Node.js + Express + Prisma
│   ├── src/
│   │   ├── routes/    # Endpoints REST
│   │   └── middleware/# Autenticação JWT
│   ├── prisma/        # Schema do banco
│   └── .env           # Configurações
├── frontend/          # Flutter Web
│   └── lib/
│       ├── core/      # Tema, rotas, constantes
│       ├── features/  # Autenticação
│       └── shared/    # Modelos e serviços
└── docs/              # Documentação
```

---

## 🔑 Endpoints da API

### Autenticação
- `POST /api/auth/register` - Criar conta
- `POST /api/auth/login` - Fazer login
- `POST /api/auth/logout` - Fazer logout
- `GET /api/auth/me` - Dados do usuário logado

### Perfil
- `GET /api/users/profile` - Ver perfil completo
- `PUT /api/users/profile` - Atualizar perfil

### Currículo Público
- `GET /api/resume/:slug` - Ver currículo (JSON Resume)

---

## ⚙️ Configurações Importantes

### Backend (.env)
```env
DATABASE_URL="postgresql://cvunic:cvunic123@localhost:5432/cvunic"
REDIS_URL="redis://localhost:6379"
JWT_SECRET="your-super-secret-jwt-key-change-in-production"
PORT=3000
```

### Frontend (api_constants.dart)
```dart
static const String baseUrl = 'http://localhost:3000';
```

---

## 🛠️ Comandos Úteis

### Backend
```powershell
npm run dev          # Iniciar em modo desenvolvimento
npm run prisma:studio # Abrir interface visual do banco
docker-compose down  # Parar banco de dados
docker-compose up -d # Iniciar banco de dados
```

### Frontend
```powershell
flutter run -d chrome            # Executar no navegador
flutter build web                # Build para produção
dart run build_runner build      # Gerar modelos JSON
flutter analyze                  # Verificar erros
```

---

## 🐛 Troubleshooting

### ❌ Erro: "Port 3000 already in use"
```powershell
# Parar processo na porta 3000
Stop-Process -Id (Get-NetTCPConnection -LocalPort 3000).OwningProcess -Force
```

### ❌ Erro: "Cannot connect to database"
```powershell
# Verificar se Docker está rodando
docker ps

# Reiniciar serviços
docker-compose down
docker-compose up -d
```

### ❌ Erro: "CORS policy"
Verifique se o backend está rodando em `localhost:3000`.

### ❌ Erro: "Flutter not found"
```powershell
# Instalar Flutter
# https://docs.flutter.dev/get-started/install/windows
```

---

## 📊 Verificar Status dos Serviços

### Backend
```powershell
# Deve retornar: {"status":"ok","message":"API is running"}
curl http://localhost:3000
```

### PostgreSQL (pgAdmin)
```
URL: http://localhost:5050
Email: admin@cvunic.com
Password: admin
```

### Redis
```powershell
docker exec -it cvunic-redis redis-cli
# Comando: PING
# Resposta esperada: PONG
```

---

## 🎯 Checklist de Setup

- [ ] Node.js instalado (v18+)
- [ ] Docker Desktop instalado e rodando
- [ ] Flutter instalado (3.9+)
- [ ] Backend: `npm install` concluído
- [ ] Backend: `.env` configurado
- [ ] Backend: Banco de dados criado (`prisma migrate`)
- [ ] Backend: Servidor rodando (`npm run dev`)
- [ ] Frontend: `flutter pub get` concluído
- [ ] Frontend: Análise sem erros (`flutter analyze`)
- [ ] Frontend: Executando (`flutter run -d chrome`)
- [ ] Teste: Registro de usuário funcionando
- [ ] Teste: Login funcionando
- [ ] Teste: Logout funcionando

---

## 📚 Próximos Passos

Após setup completo, você pode:

1. **Explorar o código**
   - Backend: `backend/src/routes/auth.routes.js`
   - Frontend: `frontend/lib/features/auth/`

2. **Adicionar novas features**
   - Edição de perfil
   - Upload de foto
   - Export PDF

3. **Customizar design**
   - Cores: `frontend/lib/core/theme/app_theme.dart`
   - Logo: Adicionar assets no `pubspec.yaml`

4. **Deploy**
   - Backend: Heroku, Railway, Render
   - Frontend: Vercel, Netlify, Firebase Hosting
   - Banco: Supabase, Neon, Railway

---

**✨ Projeto iniciado com sucesso! Bom desenvolvimento!**
