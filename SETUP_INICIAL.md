# CVUNIC — Estrutura de Projeto e Guia de Início Rápido

> Estrutura detalhada de pastas, arquivos iniciais e comandos para iniciar o desenvolvimento do CVUNIC.

---

## 📁 ESTRUTURA DE PASTAS (Monorepo Recomendado)

```
cvunic/
├── .github/
│   └── workflows/
│       ├── ci-backend.yml
│       ├── ci-frontend.yml
│       ├── deploy-staging.yml
│       └── deploy-production.yml
├── backend/
│   ├── src/
│   │   ├── config/
│   │   │   ├── database.js
│   │   │   ├── redis.js
│   │   │   └── env.js
│   │   ├── models/
│   │   │   ├── User.js
│   │   │   ├── Resume.js
│   │   │   ├── Experience.js
│   │   │   ├── Education.js
│   │   │   ├── Skill.js
│   │   │   ├── Certificate.js
│   │   │   ├── Job.js
│   │   │   └── Application.js
│   │   ├── routes/
│   │   │   ├── auth.routes.js
│   │   │   ├── resume.routes.js
│   │   │   ├── job.routes.js
│   │   │   └── application.routes.js
│   │   ├── controllers/
│   │   │   ├── authController.js
│   │   │   ├── resumeController.js
│   │   │   ├── jobController.js
│   │   │   └── applicationController.js
│   │   ├── services/
│   │   │   ├── authService.js
│   │   │   ├── resumeService.js
│   │   │   ├── pdfService.js
│   │   │   ├── emailService.js
│   │   │   ├── aiService.js
│   │   │   └── storageService.js
│   │   ├── middlewares/
│   │   │   ├── auth.middleware.js
│   │   │   ├── validation.middleware.js
│   │   │   ├── errorHandler.middleware.js
│   │   │   └── rateLimit.middleware.js
│   │   ├── utils/
│   │   │   ├── jwt.js
│   │   │   ├── hash.js
│   │   │   ├── slug.js
│   │   │   └── validators.js
│   │   ├── jobs/
│   │   │   ├── emailJob.js
│   │   │   ├── pdfJob.js
│   │   │   └── importJob.js
│   │   └── app.js
│   ├── tests/
│   │   ├── unit/
│   │   ├── integration/
│   │   └── fixtures/
│   ├── prisma/ (ou migrations/)
│   │   ├── schema.prisma
│   │   └── migrations/
│   ├── .env.example
│   ├── .gitignore
│   ├── package.json
│   ├── Dockerfile
│   └── README.md
├── frontend-web/
│   ├── lib/ (Flutter) ou src/ (React)
│   │   ├── screens/
│   │   │   ├── auth/
│   │   │   │   ├── login_screen.dart
│   │   │   │   ├── register_screen.dart
│   │   │   │   └── forgot_password_screen.dart
│   │   │   ├── onboarding/
│   │   │   │   └── welcome_screen.dart
│   │   │   ├── resume/
│   │   │   │   ├── resume_list_screen.dart
│   │   │   │   ├── resume_edit_screen.dart
│   │   │   │   └── resume_preview_screen.dart
│   │   │   ├── jobs/
│   │   │   │   ├── job_list_screen.dart
│   │   │   │   └── job_detail_screen.dart
│   │   │   └── profile/
│   │   │       ├── profile_screen.dart
│   │   │       └── settings_screen.dart
│   │   ├── widgets/
│   │   │   ├── buttons/
│   │   │   ├── inputs/
│   │   │   ├── cards/
│   │   │   └── modals/
│   │   ├── services/
│   │   │   ├── api_service.dart
│   │   │   ├── auth_service.dart
│   │   │   └── storage_service.dart
│   │   ├── models/
│   │   │   ├── user.dart
│   │   │   ├── resume.dart
│   │   │   ├── job.dart
│   │   │   └── application.dart
│   │   ├── providers/ (ou state/)
│   │   │   ├── auth_provider.dart
│   │   │   ├── resume_provider.dart
│   │   │   └── job_provider.dart
│   │   ├── utils/
│   │   │   ├── constants.dart
│   │   │   ├── validators.dart
│   │   │   └── formatters.dart
│   │   └── main.dart
│   ├── assets/
│   │   ├── images/
│   │   ├── fonts/
│   │   └── icons/
│   ├── test/
│   ├── pubspec.yaml (Flutter) ou package.json (React)
│   ├── .env.example
│   └── README.md
├── mobile/
│   ├── lib/ (mesma estrutura do frontend-web)
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml
│   └── README.md
├── docs/
│   ├── API.md
│   ├── ARCHITECTURE.md
│   ├── CONTRIBUTING.md
│   ├── DEPLOYMENT.md
│   └── CHANGELOG.md
├── scripts/
│   ├── seed-database.js
│   ├── migrate.sh
│   └── deploy.sh
├── docker-compose.yml
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 GUIA DE INÍCIO RÁPIDO

### 1. Clone e Setup Inicial

```bash
# Criar pasta do projeto
mkdir cvunic
cd cvunic

# Inicializar Git
git init
git remote add origin https://github.com/seu-usuario/cvunic.git

# Criar estrutura de pastas
mkdir -p backend/src/{config,models,routes,controllers,services,middlewares,utils,jobs}
mkdir -p backend/tests/{unit,integration,fixtures}
mkdir -p frontend-web/lib/{screens,widgets,services,models,providers,utils}
mkdir -p docs scripts
```

### 2. Setup do Backend (Node.js + Express + Prisma)

```bash
cd backend

# Inicializar projeto
npm init -y

# Instalar dependências principais
npm install express cors dotenv bcryptjs jsonwebtoken
npm install @prisma/client
npm install express-rate-limit helmet morgan winston

# Instalar dependências de desenvolvimento
npm install -D nodemon prisma jest supertest eslint prettier

# Inicializar Prisma
npx prisma init

# Criar .env
cat > .env << EOF
NODE_ENV=development
PORT=3000
DATABASE_URL="postgresql://user:password@localhost:5432/cvunic"
REDIS_URL="redis://localhost:6379"
JWT_SECRET="seu-secret-super-seguro"
JWT_EXPIRES_IN="7d"
REFRESH_TOKEN_SECRET="outro-secret-super-seguro"
REFRESH_TOKEN_EXPIRES_IN="30d"
FRONTEND_URL="http://localhost:3001"
EOF

# Copiar para .env.example (sem valores sensíveis)
cp .env .env.example
```

### 3. Configurar Prisma Schema

Edite `backend/prisma/schema.prisma`:

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id            String   @id @default(uuid())
  email         String   @unique
  passwordHash  String   @map("password_hash")
  role          String   @default("user") // user, recruiter, admin, university
  emailVerified Boolean  @default(false) @map("email_verified")
  createdAt     DateTime @default(now()) @map("created_at")
  updatedAt     DateTime @updatedAt @map("updated_at")
  
  profile       Profile?
  resumes       Resume[]
  applications  Application[]
  
  @@map("users")
}

model Profile {
  id        String   @id @default(uuid())
  userId    String   @unique @map("user_id")
  slug      String   @unique
  avatarUrl String?  @map("avatar_url")
  bio       String?
  location  String?
  phone     String?
  linkedin  String?
  github    String?
  website   String?
  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")
  
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  
  @@map("profiles")
}

model Resume {
  id        String   @id @default(uuid())
  userId    String   @map("user_id")
  slug      String   @unique
  title     String
  isPublic  Boolean  @default(false) @map("is_public")
  jsonData  Json     @map("json_data") // JSON Resume completo
  version   Int      @default(1)
  createdAt DateTime @default(now()) @map("created_at")
  updatedAt DateTime @updatedAt @map("updated_at")
  
  user         User          @relation(fields: [userId], references: [id], onDelete: Cascade)
  experiences  Experience[]
  educations   Education[]
  skills       Skill[]
  certificates Certificate[]
  
  @@map("resumes")
}

model Experience {
  id          String    @id @default(uuid())
  resumeId    String    @map("resume_id")
  company     String
  role        String
  description String?
  startDate   DateTime  @map("start_date")
  endDate     DateTime? @map("end_date")
  isCurrent   Boolean   @default(false) @map("is_current")
  location    String?
  achievements Json?    // Array de conquistas
  createdAt   DateTime  @default(now()) @map("created_at")
  updatedAt   DateTime  @updatedAt @map("updated_at")
  
  resume      Resume    @relation(fields: [resumeId], references: [id], onDelete: Cascade)
  
  @@map("experiences")
}

model Education {
  id          String    @id @default(uuid())
  resumeId    String    @map("resume_id")
  institution String
  degree      String
  field       String?
  startDate   DateTime  @map("start_date")
  endDate     DateTime? @map("end_date")
  isCurrent   Boolean   @default(false) @map("is_current")
  gpa         String?
  location    String?
  createdAt   DateTime  @default(now()) @map("created_at")
  updatedAt   DateTime  @updatedAt @map("updated_at")
  
  resume      Resume    @relation(fields: [resumeId], references: [id], onDelete: Cascade)
  
  @@map("educations")
}

model Skill {
  id        String   @id @default(uuid())
  resumeId  String   @map("resume_id")
  name      String
  category  String? // technical, soft, language, etc
  level     String? // beginner, intermediate, advanced, expert
  createdAt DateTime @default(now()) @map("created_at")
  
  resume    Resume   @relation(fields: [resumeId], references: [id], onDelete: Cascade)
  
  @@map("skills")
}

model Certificate {
  id           String   @id @default(uuid())
  resumeId     String   @map("resume_id")
  name         String
  issuer       String
  issueDate    DateTime @map("issue_date")
  expiryDate   DateTime? @map("expiry_date")
  credentialUrl String? @map("credential_url")
  badgeJson    Json?    @map("badge_json") // Open Badge JSON-LD
  createdAt    DateTime @default(now()) @map("created_at")
  updatedAt    DateTime @updatedAt @map("updated_at")
  
  resume       Resume   @relation(fields: [resumeId], references: [id], onDelete: Cascade)
  
  @@map("certificates")
}

model Job {
  id            String   @id @default(uuid())
  title         String
  company       String
  description   String
  requirements  Json     // Array de requisitos
  location      String?
  isRemote      Boolean  @default(false) @map("is_remote")
  salaryRange   String?  @map("salary_range")
  status        String   @default("active") // active, closed
  postedBy      String?  @map("posted_by") // userId do recrutador
  createdAt     DateTime @default(now()) @map("created_at")
  updatedAt     DateTime @updatedAt @map("updated_at")
  
  applications  Application[]
  
  @@map("jobs")
}

model Application {
  id           String   @id @default(uuid())
  userId       String   @map("user_id")
  jobId        String   @map("job_id")
  status       String   @default("pending") // pending, reviewed, interview, rejected, accepted
  coverLetter  String?  @map("cover_letter")
  appliedAt    DateTime @default(now()) @map("applied_at")
  updatedAt    DateTime @updatedAt @map("updated_at")
  
  user         User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  job          Job      @relation(fields: [jobId], references: [id], onDelete: Cascade)
  
  @@unique([userId, jobId])
  @@map("applications")
}
```

### 4. Criar arquivo `backend/src/app.js`

```javascript
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
require('dotenv').config();

const app = express();

// Middlewares
app.use(helmet());
app.use(cors({ origin: process.env.FRONTEND_URL }));
app.use(express.json());
app.use(morgan('combined'));

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Routes (adicionar conforme criar)
// app.use('/api/v1/auth', require('./routes/auth.routes'));
// app.use('/api/v1/resume', require('./routes/resume.routes'));

// Error handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(err.status || 500).json({
    error: {
      message: err.message || 'Internal Server Error',
      status: err.status || 500,
    },
  });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});

module.exports = app;
```

### 5. Criar `backend/package.json` scripts

```json
{
  "scripts": {
    "dev": "nodemon src/app.js",
    "start": "node src/app.js",
    "migrate": "npx prisma migrate dev",
    "migrate:deploy": "npx prisma migrate deploy",
    "studio": "npx prisma studio",
    "test": "jest --coverage",
    "test:watch": "jest --watch",
    "lint": "eslint src/",
    "format": "prettier --write \"src/**/*.js\""
  }
}
```

### 6. Rodar migrations e iniciar backend

```bash
# Rodar migrations
npx prisma migrate dev --name init

# Gerar Prisma Client
npx prisma generate

# Iniciar servidor em modo dev
npm run dev
```

### 7. Setup do Frontend (Flutter Web)

```bash
cd ../frontend-web

# Criar projeto Flutter
flutter create . --project-name cvunic_web --platforms web

# Adicionar dependências no pubspec.yaml
# provider ou riverpod (state management)
# dio (HTTP client)
# shared_preferences (local storage)
# go_router (routing)

# Rodar app
flutter run -d chrome
```

### 8. Docker Compose para desenvolvimento local

Criar `docker-compose.yml` na raiz:

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_USER: cvunic
      POSTGRES_PASSWORD: cvunic123
      POSTGRES_DB: cvunic
    ports:
      - '5432:5432'
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - '6379:6379'
    volumes:
      - redis_data:/data

volumes:
  postgres_data:
  redis_data:
```

Rodar:

```bash
docker-compose up -d
```

---

## 📝 PRÓXIMOS PASSOS IMEDIATOS

1. ✅ Estrutura de pastas criada
2. ✅ Backend inicializado com Express + Prisma
3. ✅ Frontend inicializado com Flutter Web
4. ✅ Docker Compose configurado
5. ⬜ Implementar auth endpoints (register, login, logout)
6. ⬜ Implementar telas de login e registro no frontend
7. ⬜ Implementar CRUD de currículos no backend
8. ⬜ Implementar editor de currículo no frontend
9. ⬜ Implementar exportação para PDF
10. ⬜ Implementar IA para otimização de currículo

---

## 🔧 COMANDOS ÚTEIS

### Backend
```bash
# Rodar migrations
npm run migrate

# Abrir Prisma Studio (GUI de banco de dados)
npm run studio

# Rodar testes
npm test

# Rodar em modo dev
npm run dev
```

### Frontend
```bash
# Rodar app web
flutter run -d chrome

# Build para produção
flutter build web

# Rodar testes
flutter test

# Analisar bundle size
flutter build web --analyze-size
```

### Docker
```bash
# Subir containers
docker-compose up -d

# Ver logs
docker-compose logs -f

# Parar containers
docker-compose down

# Resetar tudo (CUIDADO: apaga dados)
docker-compose down -v
```

---

> **Documento vivo**: Atualize conforme o projeto evolui e adicione novos comandos e dicas úteis.
