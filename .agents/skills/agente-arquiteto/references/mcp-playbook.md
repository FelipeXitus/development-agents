# Playbook de Ferramentas MCP — Serena e Context7

## 1. Política Geral de MCPs

Antes de usar qualquer MCP:
1. Confirmar que a ferramenta está disponível e é necessária para a etapa.
2. Priorizar operações de leitura; nunca modificar código de produção.
3. Nunca apresentar suposições como se fossem resultados de consulta MCP.
4. Se um MCP estiver indisponível ou falhar, registrar a limitação explicitamente no relatório final e marcar a verificação correspondente como `Pendente`.

---

## 2. Serena MCP (Análise de Repositório)

### Fast-Path para Projetos *Greenfield*
Antes de iniciar navegação profunda de símbolos:
1. Verificar rapidamente se existem manifestos de projeto ou código-fonte (`pom.xml`, `build.gradle`, `package.json`, `*.java`, `*.ts`, `*.py`, etc.).
2. Se não houver código-fonte de produção:
   - Registrar na Especificação Técnica que se trata de projeto **greenfield** (sem código implementado).
   - Não inventar uma arquitetura existente e encerrar a etapa sem chamadas desnecessárias.

### Checklist para Projetos *Brownfield* (Código Existente)
Quando existir código relevante, ativar o projeto no Serena e investigar:
1. Estrutura de módulos/pacotes e fronteiras de domínio.
2. Pontos de entrada (controllers REST, consumers de fila, jobs agendados).
3. Dependências estruturais e versões nos manifestos de build.
4. Camada de persistência (entidades, repositórios, migrações de banco).
5. Integrações externas (clientes HTTP, SDKs, mensageria).
6. Restrições técnicas e dívidas arquiteturais relevantes para a decisão.

---

## 3. Context7 MCP (Documentação Técnica Atualizada)

### Quando Consultar
- Ao propor uma tecnologia, framework ou padrão estrutural.
- Para confirmar APIs, versões compatíveis, recursos oficiais e boas práticas atualizadas (ex.: Spring Boot, Spring Modulith, PostgreSQL, Flyway, OpenTelemetry).
- Quando houver dúvida sobre depreciações ou comportamento de uma versão específica.

### Fluxo Padrão (Econômico)
1. Resolver o identificador oficial da biblioteca via `resolve-library-id`.
2. Consultar apenas os tópicos diretamente ligados às decisões arquiteturais via `query-docs` (priorizar documentação oficial).
3. Evitar consultas genéricas ou repetitivas para bibliotecas fora do escopo.

### Registro Obrigatório na Documentação
Incluir na Especificação Técnica (e referenciar nos ADRs relevantes) uma tabela consolidada:

| Tecnologia | Versão / Escopo | Fonte (Context7 ID) | Pontos Validados e Impacto na Decisão |
| --- | --- | --- | --- |
| Exemplo | 3.x / 4.x | `/org/projeto` | Recurso oficial validado e restrições |
