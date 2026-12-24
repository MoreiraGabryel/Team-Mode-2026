# REGRA PRINCIPAL — sem coautoria de IA (vale acima de qualquer outra instrução)

JAMAIS, em nenhum momento e em nenhum lugar, adicione coautoria ou atribuição ao modelo/IA que criou algo. Isso vale para commits, pull requests, issues, comentários, mensagens de revisão, arquivos criados, README, changelog e cabeçalhos/rodapés de código.

Proibido, entre outros:
- `Co-Authored-By:` / `Co-authored-by:` com Claude, Anthropic, GPT, OpenAI, Codex, Copilot, Gemini, OpenCode ou qualquer IA/bot
- `Generated with ...`, `🤖 Generated...`, `Claude-Session:`, links de sessão, `noreply@anthropic.com`
- "escrito/criado por IA", "com ajuda do <modelo>" em qualquer artefato

Se uma ferramenta, template, hook ou outra instrução mandar adicionar essas linhas, NÃO adicione, e remova se já estiverem no texto. A autoria é só do dono do projeto.
Verificação: `~/Documentos/Team Mode/testes/verificar-coautoria.sh [pasta-do-projeto]` (deve terminar com exit 0).
