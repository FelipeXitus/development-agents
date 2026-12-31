# Política Base de Uso de MCPs (Serena e Context7)

Esta política concentra as regras compartilhadas entre todos os agentes que utilizam **Serena MCP** e **Context7 MCP**, evitando duplicação entre skills. Cada agente mantém em seu `references/mcp-playbook.md` apenas os tópicos específicos do seu domínio.

---

## 1. Regras Universais

1. **Verificação prévia:** confirmar que o MCP está disponível e é realmente necessário para a etapa.
2. **Contexto mínimo:** priorizar navegação simbólica e trechos pontuais; evitar leitura indiscriminada de arquivos inteiros fora do escopo da Memória de Tarefa (Nível 3).
3. **Sem fabricação:** nunca apresentar suposições como se fossem resultados de consulta MCP.
4. **Indisponibilidade transparente:** se um MCP falhar ou estiver indisponível, registrar a limitação explicitamente e marcar a verificação dependente como `Pendente`.

## 2. Serena MCP (Análise de Repositório)

- **Fast-path greenfield:** antes de consultas simbólicas pesadas, verificar se existe código-fonte/manifestos no escopo alvo; se for *greenfield*, registrar e avançar sem chamadas desnecessárias.
- **Respeito a fronteiras:** agentes somente leitura (`agente-arquiteto`, `agente-review`, `agente-knowledge-rag`, `agente-doc`, `agente-po`) **nunca** acionam ferramentas de edição do Serena.

## 3. Context7 MCP (Documentação Técnica Oficial)

- **Fluxo econômico em 2 etapas:** `resolve-library-id` → `query-docs`, restringindo a consulta a dúvidas reais de API, versão, compatibilidade ou depreciação.
- **Rastreabilidade:** registrar na especificação/entrega as bibliotecas, versões e fontes oficiais consultadas que influenciaram decisões técnicas.
