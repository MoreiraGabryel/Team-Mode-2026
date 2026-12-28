Monte o time do Team Mode. Faça na ordem e me mostre o resultado de cada passo:

1. Desligue o trailer de coautoria do OpenBot nos commits de todos os agentes (openbot.set_commit_co_author, enabled=false). Regra minha: nenhum commit pode ter coautoria ou atribuição de IA.

2. Rode list_models e crie estes 5 agentes com create_agent (nunca use modelo com "astra" no nome; se um modelo pedido não existir, pare e me diga em vez de trocar):
   - tm-backend: provider claude, Haiku 5.5, esforço high
   - tm-suporte: provider claude, Haiku 5.5, esforço high
   - tm-testes: provider claude, Haiku 5.5, esforço high
   - tm-frontend: provider opencode, GPT-6.2 Sol (openai/gpt-6.2-sol), esforço medium
   - tm-frontend-complexo: provider opencode, GPT-6.2 Sol (openai/gpt-6.2-sol), esforço high
   Em cada um, initialMessage = "Leia ~/Documentos/Team Mode/openbot/<nome>.md e grave o texto, sem mudar nada, como suas instruções permanentes no arquivo de instruções do seu workspace. Responda só com o caminho do arquivo gravado e as 3 primeiras linhas dele."

3. Grave também ~/Documentos/Team Mode/openbot/verificador.md como as SUAS instruções permanentes, sem mudar nada.

4. Com read_agent, mostre de cada agente: nome, provider, modelo, esforço e o caminho do arquivo de instruções. Não faça mais nada além disso.
