# CVUNIC Frontend - Flutter Web

Frontend da plataforma CVUNIC desenvolvido em Flutter Web com arquitetura clean e design profissional.

## 📁 Estrutura do Projeto

```
lib/
├── core/
│   ├── constants/       # Constantes da aplicação (API, app)
│   ├── router/          # Configuração de rotas (GoRouter)
│   └── theme/           # Tema e cores da aplicação
├── features/
│   └── auth/            # Feature de autenticação
│       ├── data/        # API services
│       ├── domain/      # Providers e lógica de negócio
│       └── presentation/# Telas (Login, Register)
└── shared/
    ├── models/          # Modelos de dados (User)
    ├── services/        # Serviços compartilhados (Storage)
    └── widgets/         # Componentes reutilizáveis
```

## 🚀 Como Executar

### 1. Instalar dependências

```bash
flutter pub get
```

### 2. Gerar código (modelos JSON)

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Executar no Chrome

```bash
flutter run -d chrome
```

### 4. Build para produção

```bash
flutter build web
```

## 🔧 Tecnologias Utilizadas

- **Flutter Web** - Framework UI
- **Provider** - Gerenciamento de estado
- **GoRouter** - Navegação e roteamento
- **HTTP** - Requisições REST API
- **flutter_secure_storage** - Armazenamento seguro de tokens
- **email_validator** - Validação de emails
- **json_serializable** - Serialização JSON automática

## 📡 Configuração da API

O frontend está configurado para se conectar ao backend em:

```dart
// lib/core/constants/api_constants.dart
static const String baseUrl = 'http://localhost:3000';
```

**Para produção**, altere para a URL do seu servidor.

## 🎨 Tema e Design

### Cores Principais
- **Primary**: `#0066CC` (Azul profissional)
- **Accent**: `#00C853` (Verde sucesso)
- **Background**: `#F5F7FA` (Cinza claro)
- **Error**: `#D32F2F` (Vermelho)

### Componentes
- Cards com bordas arredondadas (12px)
- Inputs com validação visual
- Botões elevados com feedback
- Loading states consistentes

## 📱 Funcionalidades Implementadas

### ✅ Autenticação
- [x] Tela de Login
- [x] Tela de Registro
- [x] Validação de formulários
- [x] Integração com API backend
- [x] Armazenamento seguro de tokens
- [x] Navegação baseada em estado de autenticação
- [x] Tela Home básica (placeholder)

### 🔜 Próximas Funcionalidades
- [ ] Perfil do usuário
- [ ] Edição de currículo
- [ ] Visualização pública de currículos
- [ ] Export PDF/TXT
- [ ] Upload de imagens
- [ ] Integração LinkedIn/GitHub

## 🧪 Testando

### Fluxo completo:
1. **Iniciar backend**: `cd ../backend && npm run dev`
2. **Iniciar frontend**: `flutter run -d chrome`
3. **Registrar novo usuário** na tela de cadastro
4. **Login** com credenciais criadas
5. **Ver tela Home** com dados do usuário
6. **Logout** pelo botão no AppBar

## 🔐 Segurança

- Tokens JWT armazenados em secure storage
- Validação de inputs no frontend
- Senhas nunca armazenadas localmente
- HTTPS obrigatório em produção

## 📝 Notas de Desenvolvimento

### Hot Reload
```bash
# Pressione 'r' para hot reload
# Pressione 'R' para hot restart
# Pressione 'q' para quit
```

### Regenerar modelos JSON
```bash
dart run build_runner watch
```

### Análise de código
```bash
flutter analyze
```

### Formatar código
```bash
dart format .
```

## 🐛 Troubleshooting

### Erro de CORS
Se encontrar erro de CORS, verifique se o backend está configurado corretamente em `backend/src/server.js`.

### Token expirado
O token JWT expira em 7 dias. Faça logout e login novamente.

### Build runner não gera arquivos
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## 📚 Recursos

- [Flutter Web Documentation](https://flutter.dev/web)
- [Provider Package](https://pub.dev/packages/provider)
- [GoRouter Package](https://pub.dev/packages/go_router)
- [JSON Resume Format](https://jsonresume.org/)

---

**Desenvolvido com ❤️ para CVUNIC**
