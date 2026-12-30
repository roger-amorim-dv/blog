---
title: "Por que fazer implantações menores"
date: "2026-12-15"
topic: "DevOps"
summary: "Uma migração de banco de dados mostra como facilitar a reversão de cada versão."
art: cubes
---

Um pull request renomeia uma coluna do banco e atualiza todas as consultas que a utilizam. Os testes passam. No meio da implantação, as instâncias antigas da aplicação ainda procuram a coluna pelo nome anterior.

É nesse intervalo, quando as duas versões estão no ar, que precisamos concentrar a atenção.

## Abra espaço para as duas versões

Primeiro, crie a nova coluna. Publique uma versão que grave nas duas colunas e continue lendo a original. Quando todos os processos de escrita estiverem atualizados, copie os dados antigos em pequenos lotes e compare as colunas.

Na implantação seguinte, passe a ler a nova coluna. Continue gravando em ambas enquanto houver possibilidade de reversão. Se a nova leitura der problema, a versão antiga ainda terá os dados de que precisa.

## Deixe a limpeza para depois

Só remova a coluna antiga depois que todos os processos deixarem de ler e gravar nela e a equipe descartar a possibilidade de voltar a uma versão que dependa dela. Confira também as tarefas agendadas e as consultas dos relatórios. Uma exportação semanal pode atravessar várias implantações diárias.
