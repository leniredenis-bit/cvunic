# 🔐 Segurança e Boas Práticas - CVUNIC

## 🚨 NUNCA Commitar

### Arquivos Sensíveis
- ❌ `.env` (variáveis de ambiente)
- ❌ Chaves privadas (`.pem`, `.key`)
- ❌ Certificados SSL
- ❌ Tokens de API
- ❌ Senhas ou secrets
- ❌ Dados de produção
- ❌ Backups de banco de dados

### Arquivo Correto
✅ `.env.example` (template sem valores reais)

---

## 🔒 Checklist de Segurança

### Backend
- [ ] JWT_SECRET com no mínimo 64 caracteres
- [ ] Rate limiting configurado (✅ implementado)
- [ ] CORS restrito ao domínio correto
- [ ] Helmet.js ativado (✅ implementado)
- [ ] Validação de entrada com Zod (✅ implementado)
- [ ] Senhas com bcrypt salt >= 10 (✅ implementado)
- [ ] HTTPS em produção
- [ ] Variáveis de ambiente validadas (✅ implementado)

### Frontend
- [ ] Tokens armazenados em flutter_secure_storage (✅ implementado)
- [ ] Nunca logar tokens no console
- [ ] Validação de formulários client-side
- [ ] Sanitização de inputs
- [ ] Timeout em requisições HTTP

### Banco de Dados
- [ ] Usuário do banco com permissões mínimas
- [ ] Senha forte do PostgreSQL
- [ ] Backup automático configurado
- [ ] SSL/TLS em conexões de produção
- [ ] Índices em campos de busca

---

## 🛡️ Boas Práticas de Código

### Commits
✅ **Use Conventional Commits**
```bash
feat(auth): adicionar login com 2FA
fix(api): corrigir timeout em uploads
```

✅ **Commits pequenos e frequentes**
❌ Commits gigantes com "WIP" ou "updates"

### Branches
```
main       - Produção (sempre estável)
develop    - Desenvolvimento
feat/*     - Novas features
fix/*      - Correções de bugs
hotfix/*   - Correções urgentes em produção
```

### Pull Requests
- Título descritivo
- Descrição detalhada das mudanças
- Screenshots (se UI)
- Link para issue relacionada
- Testes passando
- Code review aprovado

---

## 🧪 Testes

### Antes de Commitar
```bash
# Backend
npm run lint        # (quando configurado)
node --check src/**/*.js

# Frontend
flutter analyze
flutter test
```

### Antes de Fazer PR
- [ ] Todos os testes passando
- [ ] Lint sem erros
- [ ] Build funcionando
- [ ] Testado manualmente
- [ ] Documentação atualizada

---

## 📦 Deploy

### Checklist de Produção
- [ ] Variáveis de ambiente configuradas
- [ ] JWT_SECRET único e forte
- [ ] CORS restrito ao domínio de produção
- [ ] DATABASE_URL com SSL
- [ ] Redis protegido com senha
- [ ] Logs estruturados configurados
- [ ] Monitoramento ativo (Sentry, etc)
- [ ] Backup automático do banco
- [ ] HTTPS configurado
- [ ] Rate limiting ajustado

### Nunca em Produção
❌ `NODE_ENV=development`
❌ `DEBUG=true`
❌ Logs verbosos
❌ CORS com `*`
❌ Dados de teste

---

## 🔑 Gestão de Secrets

### Desenvolvimento
```bash
# .env (não commitado)
JWT_SECRET=dev-secret-change-in-production
DATABASE_URL=postgresql://...
```

### Produção
Use gerenciador de secrets:
- AWS Secrets Manager
- Google Secret Manager
- Azure Key Vault
- HashiCorp Vault

### Rotação de Secrets
- [ ] JWT_SECRET: A cada 90 dias
- [ ] Database Password: A cada 6 meses
- [ ] API Keys: Quando comprometidas

---

## 📊 Monitoramento

### Logs
```javascript
// ✅ Bom
logger.info('User logged in', { userId: user.id, ip: req.ip });

// ❌ Ruim
console.log('User password:', password); // NUNCA!
```

### Métricas
- Tempo de resposta das APIs
- Taxa de erro (4xx, 5xx)
- Uso de CPU/Memória
- Conexões simultâneas ao banco
- Cache hit/miss ratio

---

## 🚀 Performance

### Backend
- [ ] Índices no banco de dados
- [ ] Cache com Redis
- [ ] Compressão gzip
- [ ] Pagination em listagens
- [ ] Query optimization

### Frontend
- [ ] Lazy loading de rotas
- [ ] Imagens otimizadas
- [ ] Debounce em buscas
- [ ] Cache de requisições
- [ ] Code splitting

---

## 📚 Documentação

### Obrigatório Documentar
- Endpoints da API (Swagger ✅)
- Modelos de dados (Prisma schema ✅)
- Variáveis de ambiente (.env.example ✅)
- Setup inicial (README.md ✅)
- Convenções de commit (COMMIT_GUIDELINES.md ✅)

### Bom Ter
- Arquitetura geral
- Fluxos de autenticação
- Decisões técnicas (ADRs)
- Troubleshooting guide

---

## ⚠️ Troubleshooting

### Backend não inicia
1. Verificar se Docker está rodando
2. Conferir variáveis de ambiente (.env)
3. Executar migrations: `npx prisma migrate dev`
4. Verificar logs: `docker-compose logs`

### Frontend não compila
1. Limpar build: `flutter clean`
2. Atualizar dependências: `flutter pub get`
3. Gerar código: `flutter pub run build_runner build`
4. Verificar erros: `flutter analyze`

### Problemas de CORS
1. Conferir CORS_ORIGIN no .env
2. Verificar se backend está rodando
3. Confirmar URL do frontend
4. Checar logs do navegador

---

**Lembre-se: Segurança primeiro, sempre! 🔒**
