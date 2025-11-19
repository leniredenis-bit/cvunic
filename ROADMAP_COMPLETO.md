# 🗺️ ROADMAP COMPLETO - CVUNIC

**Projeto:** Sistema de Currículos Unificados  
**Repositório:** https://github.com/leniredenis-bit/cvunic.git  
**Última Atualização:** 19 de Novembro de 2025

> ⚡ **LISTA DE TAREFAS ORGANIZADA POR PRIORIDADE** - Use esta lista como guia para evitar interrupções e manter o foco!

---

## 🎯 TAREFAS PRIORITÁRIAS (FAÇA AGORA!)

### 🔴 **CRÍTICO - Executar Testes Existentes**
**Estimativa:** 30 minutos  
**Pré-requisito:** Docker instalado ✅

```bash
# 1. Iniciar containers Docker
cd c:\Users\NOTEBOOK 63\Desktop\Bot Benefícios\CVUNIC
docker compose up -d

# 2. Aguardar PostgreSQL iniciar (15-30 segundos)
docker logs cvunic_postgres

# 3. Executar migrations no database de teste
cd backend
npx prisma migrate deploy --preview-feature

# 4. Rodar testes
npm test

# 5. Ver relatório de cobertura
npm run test:coverage
```

**Checklist:**
- [ ] Docker containers rodando
- [ ] Database de teste criado
- [ ] Migrations executadas
- [ ] 27 testes passando (14 auth + 13 experience)
- [ ] Cobertura > 70%

---

### 🔴 **CRÍTICO - Completar Testes Backend**
**Estimativa:** 4-5 horas  
**Arquivos a criar:** 4 arquivos de teste

#### Teste 1: Education Routes
**Arquivo:** `backend/tests/education.routes.test.js`  
**Testes:** ~13 casos

- [ ] POST /api/education - criar formação
- [ ] POST /api/education - validação de campos
- [ ] POST /api/education - requer autenticação
- [ ] GET /api/education - listar todas
- [ ] GET /api/education/:id - obter por ID
- [ ] GET /api/education/:id - 404 para inexistente
- [ ] PUT /api/education/:id - atualizar
- [ ] PUT /api/education/:id - não atualizar de outro user
- [ ] DELETE /api/education/:id - deletar
- [ ] DELETE /api/education/:id - 404 para inexistente

**Template:** Copiar de `experience.routes.test.js` e adaptar

#### Teste 2: Skill Routes
**Arquivo:** `backend/tests/skill.routes.test.js`  
**Testes:** ~15 casos

- [ ] POST /api/skills - criar skill
- [ ] POST /api/skills - validação
- [ ] GET /api/skills - listar com filtros
- [ ] GET /api/skills?category=Frontend
- [ ] GET /api/skills?level=EXPERT
- [ ] PUT /api/skills/:id - atualizar
- [ ] DELETE /api/skills/:id - deletar
- [ ] POST /api/skills/:id/endorse - endorse skill
- [ ] POST /api/skills/:id/endorse - não endorse própria skill
- [ ] POST /api/skills/:id/endorse - incrementar contador

#### Teste 3: Upload Routes
**Arquivo:** `backend/tests/upload.routes.test.js`  
**Testes:** ~10 casos

- [ ] POST /api/upload - upload sucesso
- [ ] POST /api/upload - validação de tipo (só imagens)
- [ ] POST /api/upload - validação de tamanho (max 5MB)
- [ ] POST /api/upload - requer autenticação
- [ ] DELETE /api/upload/:filename - deletar arquivo
- [ ] DELETE /api/upload/:filename - 404 para inexistente

**Nota:** Usar `supertest` com `attach()` para multipart/form-data

#### Teste 4: Resume Public Routes
**Arquivo:** `backend/tests/resume.public.routes.test.js`  
**Testes:** ~8 casos

- [ ] GET /api/cv/:slug - obter CV por slug
- [ ] GET /api/cv/:slug - 404 para user não encontrado
- [ ] GET /api/cv/:slug - validar agregação de dados
- [ ] GET /api/cv/:slug - skills agrupadas por categoria
- [ ] GET /api/cv/:slug - metadata correto
- [ ] GET /api/cv/preview/:userId - requer auth
- [ ] GET /api/cv/preview/:userId - retornar dados corretos

**Commit após completar:**
```bash
git add .
git commit -m "test: adicionar testes de Education, Skills, Upload e Resume"
git push origin master
```

---

### 🟡 **ALTA - Flutter: Visualização de CV**
**Estimativa:** 3-4 horas  
**Arquivos a criar:** 4 arquivos principais

#### Passo 1: API Service
**Arquivo:** `frontend/lib/features/resume/data/resume_api_service.dart`

```dart
class ResumeApiService {
  final Dio _dio;
  
  Future<ResumeResponse> getResumeBySlug(String slug);
  Future<ResumeResponse> getResumePreview(String userId);
}
```

- [ ] Criar classe ResumeApiService
- [ ] Método getResumeBySlug(String slug)
- [ ] Método getResumePreview(String userId)
- [ ] Tratamento de erros

#### Passo 2: Models
**Arquivo:** `frontend/lib/features/resume/data/models/resume_response.dart`

```dart
class ResumeResponse {
  final ProfileData profile;
  final List<Experience> experiences;
  final List<Education> education;
  final Map<String, List<Skill>> skills; // agrupadas por categoria
  final MetadataData metadata;
  
  factory ResumeResponse.fromJson(Map<String, dynamic> json);
}
```

- [ ] Criar ResumeResponse model
- [ ] Criar ProfileData model
- [ ] Criar MetadataData model
- [ ] Factories fromJson/toJson

#### Passo 3: Provider
**Arquivo:** `frontend/lib/features/resume/presentation/providers/resume_provider.dart`

```dart
class ResumeProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  ResumeResponse? _resumeData;
  
  Future<void> loadResumeBySlug(String slug);
  void shareResume();
  void resetState();
}
```

- [ ] Criar ResumeProvider com ChangeNotifier
- [ ] Estados: loading, error, resumeData
- [ ] Método loadResumeBySlug()
- [ ] Método shareResume()

#### Passo 4: UI Screen
**Arquivo:** `frontend/lib/features/resume/presentation/screens/resume_preview_screen.dart`

**Seções:**
- [ ] AppBar com ações (Share, Export PDF)
- [ ] Header Section (foto, nome, label, contato)
- [ ] About Section (summary/bio)
- [ ] Experiences Timeline (cards com empresa, cargo, período)
- [ ] Education Cards (instituição, grau, área)
- [ ] Skills Chips (agrupadas por categoria)
- [ ] Loading state
- [ ] Error state

**Layout:**
- [ ] Responsive (mobile + desktop)
- [ ] Scroll suave
- [ ] Cores do tema

#### Passo 5: Routing
**Arquivo:** `frontend/lib/core/routes/app_router.dart`

```dart
GoRoute(
  path: '/resume/:slug',
  name: 'resume-preview',
  builder: (context, state) {
    final slug = state.pathParameters['slug']!;
    return ResumePreviewScreen(slug: slug);
  },
)
```

- [ ] Adicionar rota /resume/:slug
- [ ] Configurar parâmetros de path
- [ ] Testar navegação

**Commit após completar:**
```bash
git add .
git commit -m "feat: adicionar tela de visualização de currículo no Flutter"
git push origin master
```

---

### 🟡 **ALTA - Exportação para PDF**
**Estimativa:** 4-5 horas

#### Backend: Endpoint PDF
**Arquivo:** `backend/src/routes/resume.pdf.routes.js`

```bash
# Instalar biblioteca
cd backend
npm install pdfkit
```

- [ ] Instalar `pdfkit` ou `@react-pdf/renderer`
- [ ] Criar template de CV profissional
- [ ] Endpoint GET /api/cv/:slug/pdf
- [ ] Headers corretos (Content-Type, Content-Disposition)
- [ ] Tratamento de erros
- [ ] Adicionar rota em server.js

**Template do PDF:**
- [ ] Header com nome, foto, contato
- [ ] Seção About
- [ ] Seção Experiences (timeline)
- [ ] Seção Education
- [ ] Seção Skills (colunas)
- [ ] Footer com link do perfil

#### Frontend: PDF Generator
**Arquivo:** `frontend/lib/features/resume/services/pdf_generator_service.dart`

```bash
# Adicionar ao pubspec.yaml
flutter pub add pdf printing path_provider
```

- [ ] Adicionar packages: pdf, printing, path_provider
- [ ] Criar PdfGeneratorService
- [ ] Método generateResumePdf(ResumeData data)
- [ ] Template profissional
- [ ] Fontes e cores customizadas

#### UI: Botão Export PDF
**Arquivo:** Atualizar `resume_preview_screen.dart`

- [ ] FloatingActionButton "Export PDF"
- [ ] Loading indicator durante geração
- [ ] Download/Share do PDF
- [ ] Toast de sucesso/erro

**Commit após completar:**
```bash
git add .
git commit -m "feat: adicionar exportação de currículo para PDF"
git push origin master
```

---

## 📋 TAREFAS MÉDIAS (PRÓXIMAS SEMANAS)

### 🟢 **Testes Frontend**
**Estimativa:** 12 horas total

#### Provider Tests
- [ ] test/providers/auth_provider_test.dart (2h)
- [ ] test/providers/profile_provider_test.dart (2h)
- [ ] test/providers/experience_provider_test.dart (2h)
- [ ] test/providers/education_provider_test.dart (2h)
- [ ] test/providers/skill_provider_test.dart (2h)

**Setup:**
```bash
cd frontend
flutter pub add mockito build_runner
flutter pub run build_runner build
```

#### Widget Tests
- [ ] test/widgets/login_screen_test.dart (1.5h)
- [ ] test/widgets/experience_screen_test.dart (1.5h)
- [ ] test/widgets/education_screen_test.dart (1.5h)
- [ ] test/widgets/skills_screen_test.dart (1.5h)

#### Integration Tests
- [ ] integration_test/login_to_cv_test.dart (3h)
- [ ] integration_test/crud_experience_test.dart (3h)

---

### 🟢 **CI/CD Pipeline**
**Estimativa:** 8 horas total

#### GitHub Actions - Backend
**Arquivo:** `.github/workflows/backend-ci.yml`

```yaml
name: Backend CI
on:
  push:
    paths:
      - 'backend/**'
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
      - run: npm ci
      - run: npm test
      - run: npm run test:coverage
      - uses: codecov/codecov-action@v3
```

- [ ] Criar workflow backend-ci.yml
- [ ] Job: Lint (ESLint)
- [ ] Job: Test (Jest + PostgreSQL service)
- [ ] Job: Build
- [ ] Job: Coverage (Codecov)
- [ ] Testar em PR

#### GitHub Actions - Frontend
**Arquivo:** `.github/workflows/frontend-ci.yml`

- [ ] Criar workflow frontend-ci.yml
- [ ] Job: Analyze (flutter analyze)
- [ ] Job: Test (flutter test)
- [ ] Job: Build Web
- [ ] Job: Build APK
- [ ] Testar em PR

#### Deploy Automático
- [ ] Escolher provedor (Railway, Render, Vercel)
- [ ] Configurar secrets no GitHub
- [ ] Workflow de deploy backend
- [ ] Workflow de deploy frontend
- [ ] Configurar variáveis de ambiente

---

### 🟢 **Segurança & Performance**
**Estimativa:** 7 horas total

#### Segurança
- [ ] Rate limiting (express-rate-limit) - 1h
- [ ] Input sanitization (express-validator) - 1h
- [ ] CORS configurado - 30min
- [ ] Helmet.js - 30min
- [ ] Validação de uploads - 1h

#### Performance
- [ ] Redis para cache - 2h
- [ ] Otimização de queries - 1h
- [ ] Compressão (gzip) - 30min
- [ ] CDN para imagens - 30min

---

## ⚪ TAREFAS BAIXAS (FUTURO)

### Features Avançadas

#### 1. Busca de Currículos
**Estimativa:** 8 horas
- [ ] Endpoint GET /api/cv/search
- [ ] Filtros: skills, location, level
- [ ] Paginação
- [ ] Ordenação por relevância
- [ ] UI de busca no frontend

#### 2. Notificações
**Estimativa:** 10 horas
- [ ] Backend: tabela notifications
- [ ] Endpoints CRUD de notificações
- [ ] WebSocket para real-time
- [ ] Frontend: badge de não lidas
- [ ] Frontend: lista de notificações

#### 3. Temas de CV
**Estimativa:** 12 horas
- [ ] 4 templates: Profissional, Criativo, Minimalista, Colorido
- [ ] Seletor no perfil
- [ ] Preview de templates
- [ ] Aplicar no PDF

#### 4. Analytics
**Estimativa:** 10 horas
- [ ] Visualizações de CV
- [ ] Cliques em links
- [ ] Dashboard de estatísticas
- [ ] Gráficos

---

## 📊 VISÃO GERAL DO PROGRESSO

### Status Atual (19/11/2025)
- ✅ **Backend:** 90% completo
- ✅ **Frontend:** 70% completo
- 🚧 **Testes:** 33% completo
- 🚧 **DevOps:** 40% completo

### Estatísticas
- **Commits:** 7 (100% conventional)
- **Linhas de Código:** ~15,000+
- **Testes Escritos:** 27
- **Documentação:** 6 arquivos

### Próxima Meta (Esta Semana)
- ✅ Executar 27 testes existentes
- ✅ Completar 46 testes backend (total 73)
- ✅ Implementar visualização de CV
- ✅ Implementar exportação PDF

**Resultado:** Backend com 90%+ de cobertura de testes, CV público funcional com PDF!

---

## 🚀 COMANDOS RÁPIDOS

### Docker
```bash
docker compose up -d              # Iniciar
docker compose down               # Parar
docker logs cvunic_postgres       # Ver logs
docker exec -it cvunic_postgres psql -U cvunic  # Acessar DB
```

### Backend
```bash
cd backend
npm install                       # Instalar deps
npm run dev                       # Dev server
npm test                          # Testes
npm run test:coverage             # Coverage
npx prisma studio                 # DB GUI
```

### Frontend
```bash
cd frontend
flutter pub get                   # Instalar deps
flutter run -d chrome             # Rodar web
flutter test                      # Testes
flutter analyze                   # Análise
```

### Git
```bash
git status                        # Ver mudanças
git add .                         # Adicionar tudo
git commit -m "tipo: mensagem"    # Commit
git push origin master            # Push
git log --oneline --graph -10     # Ver commits
```

---

## 📝 CHECKLIST ANTES DE CADA COMMIT

- [ ] Código testado localmente
- [ ] Testes passando
- [ ] Lint sem erros
- [ ] Mensagem de commit conventional (feat:, fix:, test:, docs:)
- [ ] Git add . antes de commit

---

## � ÍNDICE

1. [Fase 0: Planejamento e Preparação](#fase-0-planejamento-e-preparação)
2. [Fase 1: Infraestrutura e Arquitetura](#fase-1-infraestrutura-e-arquitetura)
3. [Fase 2: Backend - API Core](#fase-2-backend---api-core)
4. [Fase 3: Frontend - Web App](#fase-3-frontend---web-app)
5. [Fase 4: Mobile App](#fase-4-mobile-app)
6. [Fase 5: IA e Integrações](#fase-5-ia-e-integrações)
7. [Fase 6: Segurança e Compliance](#fase-6-segurança-e-compliance)
8. [Fase 7: Deploy e Monitoramento](#fase-7-deploy-e-monitoramento)
9. [Fase 8: Go-to-Market](#fase-8-go-to-market)

---

## FASE 0: PLANEJAMENTO E PREPARAÇÃO

### 0.1 Definição de Objetivos e Escopo
- [ ] Definir MVP mínimo viável (features essenciais)
- [ ] Listar features "nice to have" para v2.0+
- [ ] Criar documento de requisitos funcionais
- [ ] Criar documento de requisitos não-funcionais (performance, escalabilidade)
- [ ] Definir métricas de sucesso (KPIs)

### 0.2 Pesquisa de Mercado e Validação
- [ ] Pesquisar concorrentes diretos (LinkedIn, Indeed, etc.)
- [ ] Mapear gaps de mercado e diferenciais
- [ ] Validar hipóteses com potenciais usuários (entrevistas, surveys)
- [ ] Criar personas de usuário (candidato, recrutador, universidade)
- [ ] Definir proposta de valor única (UVP)

### 0.3 Modelagem de Dados e Arquitetura
- [ ] Criar diagrama ER (Entity-Relationship) completo
- [ ] Mapear entidades principais: User, Resume, Experience, Education, Skill, Certificate, Badge, Job, Application
- [ ] Definir relacionamentos e cardinalidades
- [ ] Criar documento de schema JSON Resume completo
- [ ] Planejar estratégia de versionamento de dados
- [ ] Definir política de soft delete vs hard delete

### 0.4 Stack Tecnológica
- [ ] **Backend**: Escolher entre Node.js/Express, Python/FastAPI, Go
- [ ] **Database**: PostgreSQL (relacional) + Redis (cache/session)
- [ ] **Storage**: AWS S3 / Google Cloud Storage (arquivos, PDFs, badges)
- [ ] **Frontend Web**: Flutter Web ou React/Next.js
- [ ] **Mobile**: Flutter (iOS + Android)
- [ ] **API**: REST + GraphQL (opcional para queries complexas)
- [ ] **Auth**: Firebase Auth / Auth0 / Supabase Auth
- [ ] **IA**: OpenAI API, LangChain, ou modelo open-source (Llama, Mistral)
- [ ] **Queue/Jobs**: BullMQ (Node) ou Celery (Python) para processamento assíncrono
- [ ] **Real-time**: Socket.io ou WebSockets para notificações
- [ ] **Search**: Elasticsearch ou Typesense para busca semântica

### 0.5 Ferramentas e Ambiente
- [ ] Configurar repositório Git (GitHub/GitLab)
- [ ] Definir branching strategy (Git Flow, Trunk-based)
- [ ] Configurar CI/CD (GitHub Actions, GitLab CI)
- [ ] Escolher provedor de cloud (AWS, GCP, Azure, Railway, Render)
- [ ] Configurar ambiente de desenvolvimento local (Docker Compose)
- [ ] Configurar linters e formatters (ESLint, Prettier, Black)
- [ ] Escolher ferramentas de gestão de projeto (Linear, Jira, Notion)
- [ ] Configurar monitoramento e logs (Sentry, LogRocket, DataDog)

### 0.6 Compliance e Legalidade
- [ ] Estudar LGPD (Brasil) e GDPR (Europa)
- [ ] Criar Termos de Uso
- [ ] Criar Política de Privacidade
- [ ] Planejar consentimento de dados (opt-in/opt-out)
- [ ] Definir política de retenção de dados
- [ ] Planejar mecanismo de exportação de dados (direito à portabilidade)
- [ ] Planejar mecanismo de exclusão de conta e dados

---

## FASE 1: INFRAESTRUTURA E ARQUITETURA

### 1.1 Configuração de Repositório
- [ ] Criar repositório monorepo ou multi-repo
- [ ] Estruturar pastas: `/backend`, `/frontend-web`, `/mobile`, `/docs`, `/scripts`
- [ ] Criar `README.md` principal com instruções de setup
- [ ] Criar `.gitignore` completo
- [ ] Configurar `.editorconfig` para consistência de código
- [ ] Adicionar badges (CI status, coverage, license)

### 1.2 Infraestrutura Cloud
- [ ] Criar conta no provedor cloud escolhido
- [ ] Configurar VPC e redes (staging, production)
- [ ] Provisionar banco de dados gerenciado (RDS, Cloud SQL)
- [ ] Configurar bucket de storage (S3, GCS)
- [ ] Configurar CDN (CloudFront, Cloudflare)
- [ ] Configurar DNS e domínio (Route53, Cloudflare DNS)
- [ ] Configurar SSL/TLS (Let's Encrypt, ACM)

### 1.3 Docker e Orquestração
- [ ] Criar `Dockerfile` para backend
- [ ] Criar `Dockerfile` para frontend web (se necessário)
- [ ] Criar `docker-compose.yml` para ambiente local
- [ ] Configurar healthchecks nos containers
- [ ] Documentar comandos de build e run
- [ ] (Opcional) Configurar Kubernetes ou ECS para produção

### 1.4 CI/CD Pipeline
- [ ] Configurar workflow de CI (testes automáticos, lint)
- [ ] Configurar workflow de CD (deploy automático em staging)
- [ ] Configurar CD para produção (manual approval ou auto-deploy)
- [ ] Integrar testes de cobertura (Codecov, Coveralls)
- [ ] Configurar notificações (Slack, Discord, e-mail)

---

## FASE 2: BACKEND - API CORE

### 2.1 Setup Inicial do Backend
- [ ] Inicializar projeto (`npm init`, `poetry init`, etc.)
- [ ] Instalar dependências principais (framework, ORM, validação)
- [ ] Configurar variáveis de ambiente (`.env`, `.env.example`)
- [ ] Configurar conexão com banco de dados
- [ ] Configurar migrations (Prisma, Alembic, TypeORM)
- [ ] Criar estrutura de pastas: `/routes`, `/controllers`, `/models`, `/services`, `/middlewares`, `/utils`

### 2.2 Autenticação e Autorização
- [ ] Implementar registro de usuário (e-mail + senha)
- [ ] Implementar login com JWT ou sessões
- [ ] Implementar refresh tokens
- [ ] Implementar OAuth2 (Google, LinkedIn, GitHub)
- [ ] Implementar verificação de e-mail (envio de link)
- [ ] Implementar reset de senha (envio de token)
- [ ] Implementar RBAC (roles: user, recruiter, admin, university)
- [ ] Implementar middleware de autenticação
- [ ] Implementar rate limiting (express-rate-limit, redis)

### 2.3 Models e Schema de Dados
- [ ] Criar model `User` (id, email, password_hash, role, created_at, updated_at)
- [ ] Criar model `Profile` (user_id, slug, avatar_url, bio, location, preferences)
- [ ] Criar model `Resume` (user_id, json_data, version, is_public, slug)
- [ ] Criar model `Experience` (resume_id, company, role, start_date, end_date, description, achievements)
- [ ] Criar model `Education` (resume_id, institution, degree, field, start_date, end_date, gpa)
- [ ] Criar model `Skill` (name, category, level, endorsed_count)
- [ ] Criar model `Certificate` (resume_id, name, issuer, issue_date, credential_url, badge_json)
- [ ] Criar model `Badge` (certificate_id, image_url, json_ld_data, verification_url)
- [ ] Criar model `Job` (title, company, description, requirements, location, remote, salary_range)
- [ ] Criar model `Application` (user_id, job_id, status, applied_at, cover_letter)
- [ ] Criar model `Endorsement` (skill_id, endorser_id, endorsee_id, created_at)
- [ ] Criar relacionamentos entre models (one-to-many, many-to-many)

### 2.4 API Endpoints - Auth
- [ ] `POST /api/v1/auth/register` - Registro de usuário
- [ ] `POST /api/v1/auth/login` - Login
- [ ] `POST /api/v1/auth/logout` - Logout
- [ ] `POST /api/v1/auth/refresh` - Refresh token
- [ ] `POST /api/v1/auth/verify-email` - Verificar e-mail
- [ ] `POST /api/v1/auth/forgot-password` - Enviar link de reset
- [ ] `POST /api/v1/auth/reset-password` - Resetar senha
- [ ] `GET /api/v1/auth/me` - Dados do usuário logado

### 2.5 API Endpoints - Resume
- [ ] `GET /api/v1/resume` - Listar currículos do usuário
- [ ] `POST /api/v1/resume` - Criar novo currículo
- [ ] `GET /api/v1/resume/:id` - Obter currículo por ID
- [ ] `PUT /api/v1/resume/:id` - Atualizar currículo
- [ ] `DELETE /api/v1/resume/:id` - Deletar currículo
- [ ] `GET /api/v1/resume/:slug/public` - Obter currículo público por slug
- [ ] `POST /api/v1/resume/:id/export/pdf` - Exportar para PDF
- [ ] `POST /api/v1/resume/:id/export/json` - Exportar JSON Resume
- [ ] `POST /api/v1/resume/:id/import/linkedin` - Importar do LinkedIn
- [ ] `POST /api/v1/resume/:id/import/github` - Importar do GitHub

### 2.6 API Endpoints - Experience
- [ ] `POST /api/v1/resume/:id/experience` - Adicionar experiência
- [ ] `PUT /api/v1/resume/:id/experience/:exp_id` - Editar experiência
- [ ] `DELETE /api/v1/resume/:id/experience/:exp_id` - Remover experiência

### 2.7 API Endpoints - Education
- [ ] `POST /api/v1/resume/:id/education` - Adicionar formação
- [ ] `PUT /api/v1/resume/:id/education/:edu_id` - Editar formação
- [ ] `DELETE /api/v1/resume/:id/education/:edu_id` - Remover formação

### 2.8 API Endpoints - Skills
- [ ] `GET /api/v1/skills` - Listar skills (autocomplete)
- [ ] `POST /api/v1/resume/:id/skills` - Adicionar skill
- [ ] `DELETE /api/v1/resume/:id/skills/:skill_id` - Remover skill
- [ ] `POST /api/v1/skills/:skill_id/endorse` - Endossar skill

### 2.9 API Endpoints - Certificates/Badges
- [ ] `POST /api/v1/resume/:id/certificates` - Adicionar certificado
- [ ] `PUT /api/v1/resume/:id/certificates/:cert_id` - Editar certificado
- [ ] `DELETE /api/v1/resume/:id/certificates/:cert_id` - Remover certificado
- [ ] `GET /api/v1/certificates/:id/verify` - Verificar autenticidade (Open Badges)

### 2.10 API Endpoints - Jobs
- [ ] `GET /api/v1/jobs` - Listar vagas (filtros, paginação)
- [ ] `GET /api/v1/jobs/:id` - Detalhes da vaga
- [ ] `POST /api/v1/jobs` - Criar vaga (recrutador)
- [ ] `PUT /api/v1/jobs/:id` - Editar vaga (recrutador)
- [ ] `DELETE /api/v1/jobs/:id` - Remover vaga (recrutador)

### 2.11 API Endpoints - Applications
- [ ] `POST /api/v1/jobs/:id/apply` - Candidatar-se a vaga
- [ ] `GET /api/v1/applications` - Listar candidaturas do usuário
- [ ] `GET /api/v1/applications/:id` - Detalhes da candidatura
- [ ] `PUT /api/v1/applications/:id/status` - Atualizar status (recrutador)

### 2.12 API Endpoints - Search
- [ ] `GET /api/v1/search/candidates` - Buscar candidatos (recrutador)
- [ ] `GET /api/v1/search/jobs` - Buscar vagas (candidato)

### 2.13 Validação e Sanitização
- [ ] Implementar validação de inputs (Joi, Zod, Pydantic)
- [ ] Sanitizar dados antes de salvar no banco
- [ ] Validar formatos de e-mail, URLs, datas
- [ ] Validar tamanho de arquivos (upload)
- [ ] Implementar mensagens de erro padronizadas

### 2.14 Middlewares e Utilitários
- [ ] Middleware de erro global (error handler)
- [ ] Middleware de logging (Winston, Pino)
- [ ] Middleware de CORS
- [ ] Middleware de rate limiting
- [ ] Utilitário de hash de senha (bcrypt, argon2)
- [ ] Utilitário de geração de slug (slugify)
- [ ] Utilitário de envio de e-mail (Nodemailer, SendGrid)
- [ ] Utilitário de upload de arquivos (Multer, S3)

### 2.15 Processamento Assíncrono
- [ ] Configurar fila de jobs (BullMQ, Celery)
- [ ] Job de envio de e-mail (verificação, reset senha)
- [ ] Job de geração de PDF
- [ ] Job de importação de dados (LinkedIn, GitHub)
- [ ] Job de análise de IA (otimização de currículo)
- [ ] Job de notificações (push, e-mail)

### 2.16 Testes do Backend
- [ ] Configurar framework de testes (Jest, Mocha, pytest)
- [ ] Criar testes unitários para utilitários
- [ ] Criar testes de integração para API endpoints
- [ ] Criar testes para autenticação e autorização
- [ ] Configurar cobertura de testes (>80%)
- [ ] Criar mocks para serviços externos (IA, e-mail, storage)

---

## FASE 3: FRONTEND - WEB APP

### 3.1 Setup Inicial do Frontend
- [ ] Inicializar projeto (Flutter Web, Create React App, Next.js)
- [ ] Configurar roteamento (Flutter Navigator, React Router, Next.js routing)
- [ ] Configurar gerenciamento de estado (Provider, Riverpod, Redux, Zustand)
- [ ] Configurar cliente HTTP (Dio, Axios, fetch)
- [ ] Configurar variáveis de ambiente (`.env.local`)
- [ ] Configurar estrutura de pastas: `/screens`, `/widgets`, `/services`, `/models`, `/utils`

### 3.2 Design System e UI
- [ ] Definir paleta de cores (primária, secundária, neutros)
- [ ] Definir tipografia (fontes, tamanhos, pesos)
- [ ] Criar componentes base (Button, Input, Card, Modal, Dropdown)
- [ ] Criar tema dark/light (opcional)
- [ ] Configurar responsividade (mobile, tablet, desktop)
- [ ] Implementar animações e transições (smooth UX)

### 3.3 Autenticação no Frontend
- [ ] Tela de Login
- [ ] Tela de Registro
- [ ] Tela de Verificação de E-mail
- [ ] Tela de Esqueci a Senha
- [ ] Tela de Reset de Senha
- [ ] Implementar OAuth2 (botões Google, LinkedIn, GitHub)
- [ ] Implementar persistência de sessão (localStorage, secure cookies)
- [ ] Implementar refresh automático de token
- [ ] Implementar logout (limpar sessão)
- [ ] Implementar guards de rota (proteger páginas autenticadas)

### 3.4 Onboarding e Perfil
- [ ] Tela de Boas-Vindas (gamificada)
- [ ] Wizard de criação de perfil (passo a passo)
- [ ] Formulário de dados pessoais
- [ ] Upload de avatar
- [ ] Configurações de privacidade
- [ ] Tela de perfil público (visualização)

### 3.5 Editor de Currículo
- [ ] Tela de dashboard de currículos
- [ ] Tela de criação de novo currículo
- [ ] Editor de experiências profissionais (add, edit, delete)
- [ ] Editor de formação acadêmica (add, edit, delete)
- [ ] Editor de skills (autocomplete, tags, níveis)
- [ ] Editor de certificados e badges
- [ ] Editor de idiomas
- [ ] Editor de projetos e portfólio
- [ ] Preview em tempo real do currículo
- [ ] Sugestões de IA (palavras-chave, melhorias)
- [ ] Validação de campos obrigatórios

### 3.6 Importação de Dados
- [ ] Tela de importação do LinkedIn
- [ ] Tela de importação do GitHub
- [ ] Upload de PDF de currículo existente (OCR)
- [ ] Preview dos dados importados
- [ ] Confirmação e ajustes antes de salvar

### 3.7 Exportação de Currículo
- [ ] Botão de exportação para PDF (ATS-friendly)
- [ ] Download de JSON Resume
- [ ] Geração de link público (unicv.com/seu-slug)
- [ ] Opções de template de PDF (clássico, moderno, minimalista)
- [ ] Personalização de cores e layout

### 3.8 Busca de Vagas
- [ ] Tela de busca de vagas
- [ ] Filtros (localização, remoto, salário, skills)
- [ ] Listagem de vagas (paginação)
- [ ] Detalhes da vaga
- [ ] Botão de candidatura rápida (1-click apply)
- [ ] Histórico de candidaturas

### 3.9 Painel do Recrutador
- [ ] Tela de busca de candidatos
- [ ] Filtros avançados (skills, experiência, badges)
- [ ] Listagem de candidatos (match score)
- [ ] Visualização de currículo público
- [ ] Download de currículo em PDF
- [ ] Convite para entrevista
- [ ] Gerenciamento de vagas (criar, editar, deletar)
- [ ] Dashboard de candidaturas (status, pipeline)

### 3.10 Dashboard de Empregabilidade
- [ ] Score de perfil (completude, otimização)
- [ ] Análise de gaps (skills faltantes para vagas desejadas)
- [ ] Recomendações de cursos e certificações
- [ ] Estatísticas (visualizações, candidaturas, matches)
- [ ] Timeline de carreira (linha do tempo visual)

### 3.11 Notificações
- [ ] Sistema de notificações em tempo real (WebSocket)
- [ ] Notificações de novas vagas compatíveis
- [ ] Notificações de status de candidatura
- [ ] Notificações de endossos e recomendações
- [ ] Configurações de notificações (e-mail, push, in-app)

### 3.12 Testes do Frontend
- [ ] Configurar framework de testes (Flutter Test, Jest, React Testing Library)
- [ ] Criar testes unitários para utilitários e models
- [ ] Criar testes de widget/componente
- [ ] Criar testes de integração (fluxos completos)
- [ ] Configurar testes E2E (Cypress, Playwright)
- [ ] Configurar cobertura de testes (>70%)

---

## FASE 4: MOBILE APP

### 4.1 Setup Inicial do Mobile
- [ ] Configurar projeto Flutter para iOS e Android
- [ ] Configurar splash screen e ícone do app
- [ ] Configurar permissões (câmera, storage, notificações)
- [ ] Configurar deep links (unicv://profile/:slug)
- [ ] Configurar push notifications (Firebase Cloud Messaging)
- [ ] Configurar analytics (Firebase Analytics, Mixpanel)

### 4.2 Adaptação das Telas Web para Mobile
- [ ] Adaptar layouts para telas menores
- [ ] Implementar navegação por bottom tab bar ou drawer
- [ ] Otimizar formulários para mobile (teclado, autocomplete)
- [ ] Implementar upload de fotos (galeria, câmera)
- [ ] Implementar share de currículo (native share sheet)

### 4.3 Features Mobile-Specific
- [ ] Notificações push
- [ ] Modo offline (cache de dados)
- [ ] Sincronização automática ao voltar online
- [ ] Biometria para login (Face ID, Touch ID, fingerprint)
- [ ] QR Code para compartilhar perfil

### 4.4 Testes Mobile
- [ ] Testes em dispositivos físicos (iOS e Android)
- [ ] Testes em diferentes tamanhos de tela
- [ ] Testes de performance (memory, CPU, battery)
- [ ] Testes de navegação e deep links
- [ ] Testes de notificações push

---

## FASE 5: IA E INTEGRAÇÕES

### 5.1 IA - Assistente de Currículo
- [ ] Integrar OpenAI API ou modelo open-source
- [ ] Implementar análise de texto (keywords, ATS score)
- [ ] Implementar sugestões de melhoria (frases, verbos de ação)
- [ ] Implementar geração de resumo profissional
- [ ] Implementar geração de cartas de apresentação
- [ ] Implementar detecção de inconsistências
- [ ] Implementar chatbot de carreira (FAQ, dúvidas)

### 5.2 IA - Matching de Vagas
- [ ] Implementar embedding de currículos (vetorização)
- [ ] Implementar embedding de vagas
- [ ] Implementar busca semântica (cosine similarity)
- [ ] Implementar score de compatibilidade (0-100%)
- [ ] Implementar recomendação de vagas (top 10 matches)
- [ ] Implementar análise preditiva (chance de aprovação)

### 5.3 Integrações - LinkedIn
- [ ] Implementar OAuth2 do LinkedIn
- [ ] Implementar scraping de perfil (com consentimento)
- [ ] Mapear dados do LinkedIn para JSON Resume
- [ ] Implementar importação de experiências e educação
- [ ] Implementar importação de skills e endorsements

### 5.4 Integrações - GitHub
- [ ] Implementar OAuth2 do GitHub
- [ ] Buscar repositórios públicos
- [ ] Analisar linguagens e tecnologias
- [ ] Importar projetos relevantes para portfólio
- [ ] Calcular score de atividade (commits, PRs, stars)

### 5.5 Integrações - Plataformas de Cursos
- [ ] Integrar API da Coursera (certificados)
- [ ] Integrar API da Udemy (certificados)
- [ ] Integrar API da edX (certificados)
- [ ] Mapear certificados para Open Badges
- [ ] Atualização automática de skills ao concluir curso

### 5.6 Integrações - ATS e Job Boards
- [ ] Estudar APIs de Gupy, Catho, Indeed
- [ ] Implementar envio automático de candidaturas
- [ ] Implementar sincronização de status de candidatura
- [ ] Implementar webhook para atualização de vagas

### 5.7 Integrações - Blockchain (Opcional/Futuro)
- [ ] Estudar Ethereum, Polygon, ou Hyperledger
- [ ] Implementar registro de certificados em blockchain
- [ ] Implementar verificação de autenticidade via hash
- [ ] Implementar smart contracts para badges

---

## FASE 6: SEGURANÇA E COMPLIANCE

### 6.1 Segurança da API
- [ ] Implementar HTTPS obrigatório
- [ ] Implementar CORS restritivo
- [ ] Implementar rate limiting por IP e por usuário
- [ ] Implementar proteção contra SQL injection (usar ORM)
- [ ] Implementar proteção contra XSS (sanitização)
- [ ] Implementar proteção contra CSRF (tokens)
- [ ] Implementar Content Security Policy (CSP)
- [ ] Implementar HSTS (Strict Transport Security)
- [ ] Implementar secrets rotation (chaves API, tokens)

### 6.2 Segurança de Dados
- [ ] Criptografar senhas com bcrypt/argon2
- [ ] Criptografar dados sensíveis em repouso (AES-256)
- [ ] Implementar backup automático de banco de dados
- [ ] Implementar política de retenção de backups
- [ ] Implementar audit logs (quem fez o quê e quando)
- [ ] Implementar 2FA (Two-Factor Authentication) - opcional

### 6.3 LGPD e GDPR
- [ ] Implementar consentimento explícito para coleta de dados
- [ ] Implementar opt-out de marketing e comunicações
- [ ] Implementar exportação de dados do usuário (JSON)
- [ ] Implementar exclusão de conta e dados (direito ao esquecimento)
- [ ] Implementar anonimização de dados para analytics
- [ ] Criar página de Termos de Uso
- [ ] Criar página de Política de Privacidade
- [ ] Implementar cookie consent banner (LGPD/GDPR)

### 6.4 Auditoria de Segurança
- [ ] Realizar pentest (teste de penetração)
- [ ] Realizar auditoria de código (SAST - Static Application Security Testing)
- [ ] Realizar auditoria de dependências (OWASP Dependency Check)
- [ ] Implementar monitoring de vulnerabilidades (Snyk, Dependabot)
- [ ] Criar plano de resposta a incidentes

---

## FASE 7: DEPLOY E MONITORAMENTO

### 7.1 Deploy em Staging
- [ ] Configurar ambiente de staging (cópia de produção)
- [ ] Deploy automático via CI/CD em staging
- [ ] Configurar banco de dados de staging
- [ ] Configurar variáveis de ambiente de staging
- [ ] Testar funcionalidades críticas em staging

### 7.2 Deploy em Produção
- [ ] Configurar ambiente de produção
- [ ] Configurar auto-scaling (horizontal e vertical)
- [ ] Configurar load balancer
- [ ] Configurar DNS e domínio customizado
- [ ] Configurar SSL/TLS (certificado válido)
- [ ] Configurar CDN para assets estáticos
- [ ] Deploy manual inicial em produção
- [ ] Configurar deploy automático com approval

### 7.3 Monitoramento e Observabilidade
- [ ] Configurar logging centralizado (CloudWatch, Loggly)
- [ ] Configurar monitoramento de uptime (Pingdom, UptimeRobot)
- [ ] Configurar monitoramento de performance (New Relic, DataDog)
- [ ] Configurar alertas de erros (Sentry, Rollbar)
- [ ] Configurar dashboards de métricas (Grafana, CloudWatch)
- [ ] Configurar alertas críticos (downtime, alta latência, erros 5xx)

### 7.4 Performance e Otimização
- [ ] Implementar cache de respostas (Redis)
- [ ] Implementar compressão de responses (gzip, brotli)
- [ ] Otimizar queries de banco de dados (indexes, explain)
- [ ] Implementar lazy loading de imagens
- [ ] Implementar pagination em listagens
- [ ] Implementar CDN para assets (imagens, CSS, JS)
- [ ] Realizar load testing (Apache Bench, k6, Locust)
- [ ] Otimizar bundle size do frontend (code splitting, tree shaking)

### 7.5 Backup e Disaster Recovery
- [ ] Configurar backup automático de banco de dados (diário)
- [ ] Configurar backup de arquivos (S3 versioning)
- [ ] Testar restauração de backup
- [ ] Criar plano de disaster recovery (RTO, RPO)
- [ ] Configurar replicação de banco de dados (read replicas)

---

## FASE 8: GO-TO-MARKET

### 8.1 Beta Testing
- [ ] Recrutar beta testers (candidatos e recrutadores)
- [ ] Criar formulário de feedback
- [ ] Coletar bugs e sugestões
- [ ] Priorizar correções críticas
- [ ] Realizar iterações rápidas (sprints de 1 semana)

### 8.2 Marketing e Comunicação
- [ ] Criar landing page de lançamento
- [ ] Criar vídeo demo do produto
- [ ] Criar conta no Product Hunt
- [ ] Criar contas nas redes sociais (LinkedIn, Twitter, Instagram)
- [ ] Criar blog com conteúdo educativo (SEO)
- [ ] Criar press kit (logo, screenshots, descrição)
- [ ] Enviar para sites de notícias tech (TechCrunch, The Verge)

### 8.3 Parcerias e Integrações
- [ ] Contatar universidades para emissão de badges
- [ ] Contatar bootcamps para integração
- [ ] Contatar empresas de recrutamento para piloto
- [ ] Contatar ATS brasileiros (Gupy, Solides) para integração

### 8.4 Lançamento Oficial
- [ ] Definir data de lançamento
- [ ] Preparar comunicado de imprensa
- [ ] Enviar e-mails para lista de espera
- [ ] Publicar no Product Hunt
- [ ] Publicar em comunidades relevantes (Reddit, Dev.to)
- [ ] Fazer live demo (YouTube, LinkedIn Live)

### 8.5 Pós-Lançamento
- [ ] Monitorar métricas de adoção (signups, DAU, MAU)
- [ ] Coletar feedback dos usuários
- [ ] Priorizar roadmap de melhorias
- [ ] Iterar com base em dados (A/B testing)
- [ ] Escalar infraestrutura conforme crescimento

---

## 📊 MÉTRICAS DE SUCESSO

### KPIs de Produto
- [ ] Número de usuários registrados
- [ ] Número de currículos criados
- [ ] Número de candidaturas enviadas
- [ ] Taxa de conversão (visita → cadastro → currículo criado)
- [ ] Retention rate (D1, D7, D30)
- [ ] Churn rate
- [ ] NPS (Net Promoter Score)

### KPIs Técnicos
- [ ] Uptime (>99.9%)
- [ ] Latência média de API (<200ms p95)
- [ ] Taxa de erro (<1%)
- [ ] Cobertura de testes (>80%)
- [ ] Tempo de build e deploy (<10min)

---

## ✅ CHECKLIST FINAL ANTES DO LANÇAMENTO

- [ ] Todos os endpoints da API estão documentados (Swagger/Postman)
- [ ] Todos os testes passam (backend e frontend)
- [ ] Cobertura de testes atingida (>80% backend, >70% frontend)
- [ ] Política de Privacidade e Termos de Uso publicados
- [ ] LGPD/GDPR compliance verificado
- [ ] Pentest realizado e vulnerabilidades corrigidas
- [ ] Monitoring e alertas configurados
- [ ] Backup automático funcionando
- [ ] SSL/TLS configurado
- [ ] DNS configurado
- [ ] CDN configurado
- [ ] Rate limiting testado
- [ ] Load testing realizado (suporta 1000 req/s?)
- [ ] Rollback plan preparado
- [ ] Documentação para desenvolvedores completa
- [ ] Onboarding de novos desenvolvedores testado
- [ ] Suporte ao cliente preparado (FAQ, e-mail, chat)

---

> **Documento vivo**: Este roadmap deve ser atualizado conforme o projeto evolui. Marque os checkboxes à medida que completa as tarefas.

**Próximos passos**: Revisar este roadmap, ajustar prioridades e iniciar a Fase 0 com planejamento detalhado.
