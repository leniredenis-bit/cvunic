# CVUNIC — Plataforma de Identidade Profissional Universal

## I. VISÃO CENTRAL — O Conceito Ampliado

O UNICV (Currículo Unificado) transcende o currículo tradicional. Ele representa uma infraestrutura global de identidade profissional digital, atuando como a camada universal que conecta profissionais, plataformas de vagas, empresas, instituições de ensino e sistemas de verificação.

### 1. Definição Macro

O UNICV é composto por três pilares:

#### A. Identidade Digital Verificada (IDV)
- Um passaporte de carreira universal, onde:
  - identidade,
  - histórico profissional,
  - formação,
  - certificações
- são validados, rastreados e padronizados.

#### B. Perfil Dinâmico e Vivo
- A evolução da jornada profissional acontece automaticamente:
  - Conclusão de cursos,
  - Novas experiências,
  - Certificados verificados,
  - Recomendações,
  - Histórico de candidaturas,
  - Métricas de desempenho.
- O perfil se adapta e melhora continuamente, com suporte de IA.

#### C. API de Carreira
- Uma camada padronizada para que qualquer software possa:
  - consumir dados,
  - preencher cadastros,
  - validar informações,
  - processar currículos automaticamente.
- Sem mais “enviar o currículo do zero”.

## II. FUNDAMENTAÇÃO ESTRUTURAL — Relatório de Mercado Integrado

### 2.1. Panorama do Mercado de Recrutamento

O UNICV deve dialogar com três universos principais:

#### A. Redes Profissionais
- LinkedIn
  - Foco: networking, recrutamento executivo, perfis detalhados.

#### B. Job Boards Globais
- Indeed
- ZipRecruiter
- Glassdoor
  - Foco: volume massivo de vagas + ATS integrado.

#### C. ATS/Portais de Vagas Nacionais
- Gupy
- Solides
- Catho
- Infojobs
- Kenoby
  - Foco: gestão de candidatos, triagem automática, testes online.

#### D. Nichos Técnicos
- GeekHunter
- Revelo
  - Foco: avaliação técnica + recrutamento especializado.

> **Conclusão de mercado:**
> Compatibilidade ATS é absolutamente crítica. Currículos são ranqueados e lidos por robôs. Sem formatação compatível, o candidato nem aparece para o recrutador.

## III. ESTRUTURA IDEAL DO CURRÍCULO — Padrão de Dados e Campos

### 3.1. Campos essenciais

| Seção                | Campos Essenciais                                      | Observação                                 |
|----------------------|-------------------------------------------------------|--------------------------------------------|
| Dados Pessoais       | Nome, telefone, email, cidade/estado, links           | Evitar dados sensíveis. LGPD friendly.     |
| Resumo Profissional  | 1–2 parágrafos                                        | Deve ter palavras-chave relevantes.        |
| Experiência Prof.    | Cargo, empresa, cidade/estado, datas, conquistas      | Foco em resultados e métricas. Cronológico |
| Formação             | Curso, instituição, cidade/estado, datas, status      | Manter conciso.                            |
| Skills               | Hard e soft skills                                    | Essencial para ATS.                        |
| Extras               | Idiomas, cursos, projetos, voluntariado               | Badges verificáveis.                       |

## IV. PADRÕES TÉCNICOS DO UNICV — Interoperabilidade Total

### 4.1. Padrão Core de Dados
- **JSON Resume**: padrão oficial para dados internos e externos.
  - Compatibilidade global
  - Semântica padronizada
  - Integração nativa com ATS
  - Fácil transformação para PDF, HTML e TXT

### 4.2. Skills — Ontologia Global (OHG)
- Padroniza nomes
- Facilita matching
- Melhora análise semântica da IA

### 4.3. Credenciais Verificáveis
- **Open Badges (PNG/SVG + JSON-LD embutido)**
  - Certificações com metadados
  - Verificação instantânea
  - Histórico confiável
  - Compatibilidade com universidades e bootcamps

## V. ARQUITETURA DO UNICV — MVP e Expansões

### 5.1. MVP (UNICV v1.0) — O Mínimo Absoluto

#### A. Módulos Essenciais de Entrada
| Módulo                | Função                  | Tecnologia                  |
|-----------------------|------------------------|-----------------------------|
| Importação Rápida     | Preenchimento inicial  | LinkedIn/GitHub + OCR       |
| Histórico Profissional| Experiências + métricas| Editor focado em conquistas |
| Credenciais Verificáveis| Upload e leitura      | Open Badges + JSON-LD       |

#### B. Módulos Essenciais de Saída
- Exportação ATS-Friendly (PDF simples, TXT)
- Exportação JSON Resume
- Link Público Dinâmico: `unicv.com/seu-nome`

#### C. API de Carreira (v1.0)
- `GET /resume/{id}`
- `GET /resume/{slug}/public`
- `POST /apply`
- `POST /sync` (futuro)

## VI. IA COMO DIFERENCIAL — Módulos Inteligentes

| Módulo IA                  | Função                                    |
|----------------------------|-------------------------------------------|
| Assistente de Palavras-Chave| Aumenta compatibilidade com vagas         |
| Otimizador de Resultados   | Melhora textos com métricas               |
| Gerador de Resumo Adaptado | Versões diferentes do resumo profissional |

## VII. EXPANSÕES VISIONÁRIAS — Moonshots

1. **DNA de Carreira**
   - Perfil preditivo baseado em experiência, comportamento, ritmo de aprendizado.
2. **Gamificação Profunda**
   - Badges, níveis, evolução automática.
3. **Blockchain para Registro de Carreira**
   - Hash imutável para experiências, certificados, recomendações.
4. **Autoaplicação Inteligente**
   - Sistema envia candidaturas automáticas, com carta de apresentação e currículo adaptado.
5. **Perfis Multimodais**
   - CV em vídeo, áudio, HTML interativo.

## VIII. RELATÓRIO DE MERCADO — Integrado ao Documento

### 8.1. Necessidades críticas do mercado
- Compatibilidade ATS
- Dados padronizados
- API para recrutadores
- Verificação de autenticidade
- Exportação universal

## IX. RECOMENDAÇÕES FINAIS — O Caminho do UNICV
- Adotar JSON Resume como padrão interno e externo.
- Priorizar exportação ATS-Friendly acima de tudo.
- Implementar Open Badges desde o início.
- Criar estratégia híbrida de integração: PDF + JSON + APIs parceiras.
- Focar em IA para diferenciação imediata.

---

> Documento inicial do conceito CVUNIC. Expanda e evolua conforme o projeto avança.
