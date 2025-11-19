# 🚀 CVUNIC - Universal Professional Identity

[![Node.js](https://img.shields.io/badge/Node.js-18+-green.svg)](https://nodejs.org/)
[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue.svg)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue.svg)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> Plataforma unificada de identidade profissional para criação e gestão de currículos universais.

---

## 📋 Índice

- [Sobre o Projeto](#sobre-o-projeto)
- [Tecnologias](#tecnologias)
- [Pré-requisitos](#pré-requisitos)
- [Instalação](#instalação)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Funcionalidades](#funcionalidades)
- [Documentação](#documentação)
- [Scripts Disponíveis](#scripts-disponíveis)
- [Contribuindo](#contribuindo)

---

## 🎯 Sobre o Projeto

**CVUNIC** (Universal Professional Identity) é uma plataforma moderna para criação, gestão e compartilhamento de currículos profissionais. O projeto segue o padrão **JSON Resume** e oferece uma API REST robusta com frontend responsivo em Flutter Web.

### 🌟 Diferenciais

- ✅ **Identidade Única**: URL personalizada para cada profissional (`cvunic.com/seu-slug`)
- ✅ **JSON Resume Standard**: Compatível com ferramentas globais
- ✅ **API Documentada**: Swagger/OpenAPI automático
- ✅ **Segurança First**: JWT, bcrypt, rate limiting, validação de env
- ✅ **Modern Stack**: Node.js + Flutter Web + PostgreSQL + Redis

---

## 🛠️ Tecnologias

### Backend
- **Node.js 18+** - Runtime JavaScript
- **Express 4.18** - Framework web
- **Prisma 5.7** - ORM moderno
- **PostgreSQL 16** - Banco de dados relacional
- **Redis 7** - Cache e sessões
- **JWT** - Autenticação stateless
- **Swagger/OpenAPI** - Documentação automática
- **Zod** - Validação de schemas

### Frontend
- **Flutter 3.9.2** - Framework UI multiplataforma
- **Dio 5.4** - Cliente HTTP avançado
- **Provider 6.1** - Gerenciamento de estado
- **GoRouter 13.0** - Navegação declarativa
- **json_serializable** - Serialização automática

### Infraestrutura
- **Docker Compose** - Orquestração de containers
- **pgAdmin** - Administração PostgreSQL
- **Nodemon** - Hot reload backend

---

## 📦 Pré-requisitos

Antes de começar, certifique-se de ter instalado:

- [Node.js 18+](https://nodejs.org/)
- [Flutter 3.9.2+](https://flutter.dev/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Git](https://git-scm.com/)

---

## 🚀 Instalação

### 1️⃣ Clone o Repositório

```bash
git clone <url-do-repositorio>
cd CVUNIC
```

### 2️⃣ Configure o Backend

```bash
cd backend

# Instalar dependências
npm install

# Copiar variáveis de ambiente
cp .env.example .env

# Editar .env com suas configurações
# IMPORTANTE: Altere o JWT_SECRET para um valor seguro!

# Subir banco de dados (Docker)
docker-compose up -d

# Executar migrations
npx prisma migrate dev

# Iniciar servidor
npm run dev
```

O backend estará rodando em **http://localhost:3000**

### 3️⃣ Configure o Frontend

```bash
cd ../frontend

# Instalar dependências
flutter pub get

# Gerar código (JSON serialization)
flutter pub run build_runner build --delete-conflicting-outputs

# Iniciar aplicação
flutter run -d chrome
```

O frontend estará rodando em **http://localhost:8080** (ou porta atribuída pelo Flutter)

---

## 📁 Estrutura do Projeto

```
CVUNIC/
├── backend/
│   ├── src/
│   │   ├── config/          # Configurações (Swagger, Env, etc)
│   │   ├── middleware/      # Middlewares (Auth, Error Handler)
│   │   ├── routes/          # Rotas da API
│   │   │   ├── auth.routes.js
│   │   │   ├── user.routes.js
│   │   │   ├── experience.routes.js
│   │   │   ├── education.routes.js
│   │   │   └── skill.routes.js
│   │   ├── prisma/          # Schema do banco
│   │   └── server.js        # Entry point
│   ├── docker-compose.yml
│   ├── .env.example
│   └── package.json
│
├── frontend/
│   ├── lib/
│   │   ├── core/            # Theme, Router, Constants, Network
│   │   ├── features/        # Features por módulo (Auth, Profile, etc)
│   │   │   ├── auth/
│   │   │   ├── profile/
│   │   │   ├── experience/
│   │   │   └── education/
│   │   └── shared/          # Models, Widgets compartilhados
│   ├── pubspec.yaml
│   └── main.dart
│
├── .gitignore
├── COMMIT_GUIDELINES.md
├── STATUS_IMPLEMENTACAO.md
└── README.md
```

---

## ✨ Funcionalidades

### ✅ Implementadas

- [x] **Autenticação JWT**
  - Registro de usuários
  - Login/Logout
  - Proteção de rotas
  
- [x] **Perfil de Usuário**
  - Edição de informações pessoais
  - Indicador de completude (0-100%)
  - Validação de campos
  
- [x] **Experiências Profissionais**
  - CRUD completo (Backend + Frontend)
  - Ordenação por data
  - Flag "Trabalho Atual"
  
- [x] **Formação Acadêmica**
  - CRUD completo (Backend + Frontend)
  - Tipos: Ensino Médio até Pós-Doutorado
  - Flag "Cursando"
  
- [x] **Habilidades (Skills)**
  - CRUD completo (Backend)
  - Níveis: BEGINNER, INTERMEDIATE, ADVANCED, EXPERT
  - Sistema de endorsements

### 🚧 Em Desenvolvimento

- [ ] **Upload de Foto de Perfil**
- [ ] **Visualização de Currículo Público**
- [ ] **Geração de PDF**
- [ ] **Testes Automatizados**
- [ ] **CI/CD Pipeline**

---

## 📚 Documentação

### Swagger API

Após iniciar o backend, acesse a documentação interativa da API:

**http://localhost:3000/api-docs**

### Endpoints Principais

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| POST | `/api/auth/register` | Registrar novo usuário |
| POST | `/api/auth/login` | Fazer login |
| GET | `/api/auth/me` | Obter usuário logado |
| GET/PUT | `/api/users/profile` | Perfil do usuário |
| GET/POST/PUT/DELETE | `/api/experiences` | Experiências profissionais |
| GET/POST/PUT/DELETE | `/api/education` | Formação acadêmica |
| GET/POST/PUT/DELETE | `/api/skills` | Habilidades |

---

## 🔧 Scripts Disponíveis

### Backend

```bash
npm run dev          # Iniciar em modo desenvolvimento (nodemon)
npm start            # Iniciar em produção
npm run db:migrate   # Executar migrations
npm run db:studio    # Abrir Prisma Studio
npm run db:seed      # Popular banco com dados teste
```

### Frontend

```bash
flutter run -d chrome           # Executar no Chrome
flutter analyze                 # Analisar código
flutter test                    # Executar testes
flutter pub run build_runner build  # Gerar código
```

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Por favor, siga estas diretrizes:

1. **Fork** o projeto
2. Crie uma **branch** para sua feature (`git checkout -b feat/nova-feature`)
3. **Commit** suas mudanças seguindo o [Conventional Commits](./COMMIT_GUIDELINES.md)
4. **Push** para a branch (`git push origin feat/nova-feature`)
5. Abra um **Pull Request**

### 📝 Convenção de Commits

Este projeto segue o padrão **Conventional Commits**. Exemplos:

```bash
feat(experience): adicionar CRUD de experiências
fix(auth): corrigir validação de email
docs(readme): atualizar instruções de instalação
refactor(api): extrair validação para middleware
```

Veja [COMMIT_GUIDELINES.md](./COMMIT_GUIDELINES.md) para mais detalhes.

---

## 📄 Licença

Este projeto está sob a licença MIT. Veja [LICENSE](LICENSE) para mais informações.

---

## 👥 Autores

- **CVUNIC Team** - *Desenvolvimento inicial*

---

## 🙏 Agradecimentos

- [JSON Resume](https://jsonresume.org/) - Padrão de currículo
- [Prisma](https://www.prisma.io/) - ORM incrível
- [Flutter](https://flutter.dev/) - Framework UI
- Comunidade Open Source

---

**Desenvolvido com ❤️ por CVUNIC Team**
