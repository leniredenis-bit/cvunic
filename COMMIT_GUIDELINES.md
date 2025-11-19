# 📜 Convenção de Commits - CVUNIC

Este projeto segue a convenção de **Conventional Commits** para manter um histórico de commits limpo e semântico.

## 🎯 Formato

```
<tipo>(<escopo>): <descrição curta>

[corpo opcional]

[rodapé opcional]
```

## 📋 Tipos de Commit

### Principais
- **feat**: Nova funcionalidade para o usuário
  - Exemplo: `feat(auth): adicionar login com JWT`
  
- **fix**: Correção de bug
  - Exemplo: `fix(profile): corrigir validação de telefone`
  
- **docs**: Alterações na documentação
  - Exemplo: `docs(readme): atualizar instruções de setup`
  
- **style**: Formatação, ponto e vírgula, etc (sem mudança de lógica)
  - Exemplo: `style(backend): formatar código com prettier`
  
- **refactor**: Refatoração de código (sem adicionar features ou corrigir bugs)
  - Exemplo: `refactor(api): extrair validação para middleware`
  
- **perf**: Melhorias de performance
  - Exemplo: `perf(db): adicionar índice em users.email`
  
- **test**: Adicionar ou corrigir testes
  - Exemplo: `test(auth): adicionar testes para login`
  
- **chore**: Mudanças em ferramentas, configurações, dependencies
  - Exemplo: `chore(deps): atualizar prisma para v5.7.1`
  
- **ci**: Mudanças em CI/CD
  - Exemplo: `ci(github): adicionar workflow de testes`

## 🏷️ Escopos Sugeridos

### Backend
- `auth` - Autenticação
- `profile` - Perfil do usuário
- `experience` - Experiências profissionais
- `education` - Formação acadêmica
- `skills` - Habilidades
- `api` - Endpoints gerais
- `db` - Database/Prisma
- `config` - Configurações

### Frontend
- `ui` - Interface do usuário
- `auth` - Autenticação
- `profile` - Perfil
- `experience` - Experiências
- `education` - Educação
- `router` - Navegação
- `state` - Gerenciamento de estado

### Geral
- `deps` - Dependências
- `docker` - Docker/Infraestrutura
- `docs` - Documentação

## ✅ Exemplos Bons

```bash
feat(experience): adicionar CRUD de experiências profissionais
fix(auth): corrigir expiração de token JWT
docs(api): documentar endpoints com Swagger
refactor(frontend): migrar http para dio
chore(deps): atualizar flutter para 3.9.2
test(profile): adicionar testes unitários para provider
perf(api): otimizar query de listagem de skills
```

## ❌ Exemplos Ruins

```bash
update stuff
fixed bug
WIP
changes
asdfasdf
minor changes
```

## 🔄 Breaking Changes

Se a mudança quebra compatibilidade, adicione `BREAKING CHANGE:` no rodapé:

```bash
feat(api): alterar formato de resposta de experiências

BREAKING CHANGE: O campo 'company' agora retorna um objeto ao invés de string
```

## 💡 Dicas

1. **Use verbos no imperativo**: "adicionar" não "adicionado"
2. **Primeira linha <= 72 caracteres**
3. **Corpo do commit**: Explique o "por quê", não o "o quê"
4. **Um commit = Uma mudança lógica**
5. **Teste antes de commitar**

## 🚀 Workflow Recomendado

```bash
# 1. Fazer mudanças
git add .

# 2. Commitar com mensagem semântica
git commit -m "feat(experience): adicionar formulário de edição"

# 3. Push
git push origin main
```

## 📚 Referências

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Semantic Versioning](https://semver.org/)
