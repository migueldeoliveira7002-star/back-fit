--- regra de negocio 1: receita de cada mes.
--- para que serve: o dono da academia usa para acompanhar o faturamento mes a mes.
--- regra: so conta o pagamento com status pago, porque pendente e atrasado ainda nao entraram no caixa.
USE Academia;
GO
WITH receita_mensal AS (
    SELECT YEAR(data_pagamento)  AS ano,
           MONTH(data_pagamento) AS mes,
           COUNT(*)              AS qtd_pagamentos,
           SUM(valor)            AS receita
    FROM Pagamento
    WHERE status = 'Pago'
    GROUP BY YEAR(data_pagamento), MONTH(data_pagamento)
)

--- aqui so mostramos o que a cte calculou, em ordem de data
SELECT ano, mes, qtd_pagamentos, receita
FROM receita_mensal
ORDER BY ano, mes;
GO



--- regra de negocio 2: alunos com mensalidade em aberto.
--- para que serve: o financeiro usa para saber quem cobrar primeiro, quem deve mais aparece no topo, com o telefone para entrar em contato.
--- regra: mensalidade em aberto e que esta com status pendente ou atrasado.
USE Academia;
GO
SELECT a.id_aluno,
       a.nome,
       a.telefone,
       COUNT(*)     AS mensalidades_em_aberto,
       SUM(g.valor) AS total_devido,
       ROUND(100.0 * SUM(g.valor) / (SELECT SUM(valor) FROM Pagamento WHERE status IN ('Pendente', 'Atrasado')), 2) AS pct_do_total_em_aberto
FROM Pagamento g
JOIN Assinatura s ON s.id_assinatura = g.id_assinatura
JOIN Aluno a ON a.id_aluno = s.id_aluno

--- so as mensalidades em aberto
WHERE g.status IN ('Pendente', 'Atrasado')
GROUP BY a.id_aluno, a.nome, a.telefone

--- quem deve mais aparece primeiro
ORDER BY total_devido DESC;
GO

--- regra de negocio 3: ranking das modalidades com mais presenca
--- para que serve: a coordenacao usa para decidir onde investir, por exemplo manter, aumentar ou cortar os horarios de uma modalidade
--- regra: conta so a presenca confirmada (presente igual a um)
USE Academia;
GO

--- as datas abaixo sao as das aulas do insert into aula: da primeira aula ate a ultima
--- se mudar os dados, troque as datas para o periodo que voce quer analisar
DECLARE @inicio DATE = '2026-11-02', @fim DATE = '2026-11-21';

SELECT m.nome AS modalidade,
       COUNT(*) AS presencas,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS ranking
FROM Presenca p
JOIN Aula au ON au.id_aula = p.id_aula
JOIN Modalidade m ON m.id_modalidade = au.id_modalidade
WHERE p.presente = 1
  AND au.data_aula BETWEEN @inicio AND @fim
GROUP BY m.id_modalidade, m.nome
ORDER BY ranking, m.nome;
GO

--- regra de negocio 4: avaliacao fisica mais recente de cada aluno.
--- pergunta: qual a avaliacao fisica mais recente de cada aluno e qual o imc dele?
--- para que serve: o instrutor usa para acompanhar como o aluno esta agora e mostrar o resultado do treino para ele.
USE Academia;
GO

WITH avaliacoes AS (
    SELECT id_aluno, data_avaliacao, peso, altura, percentual_gordura,
           ROW_NUMBER() OVER (PARTITION BY id_aluno ORDER BY data_avaliacao DESC) AS ordem
    FROM Avaliacao_Fisica
)
--- fica so com a avaliacao numero um de cada aluno e calcula o imc com a function
SELECT a.nome,
       av.data_avaliacao,
       av.peso,
       av.altura,
       av.percentual_gordura,
       dbo.fn_CalcularIMC(av.peso, av.altura) AS imc
FROM avaliacoes av
JOIN Aluno a ON a.id_aluno = av.id_aluno
WHERE av.ordem = 1
ORDER BY a.nome;
GO

--- regra de negocio 5: assinaturas perto de vencer
--- pergunta: quais alunos estao com a assinatura ativa vencendo em um periodo, para entrar em contato e renovar?
--- para que serve: a recepcao e o comercial usam para ligar para o aluno antes da assinatura acabar, assim a academia nao perde o aluno e garante a renovacao.
--- regra: so entra assinatura com status ativa e a data de vencimento tem que estar dentro do periodo informado.
USE Academia;
GO

--- se a procedure ja existir, ela e apagada antes de ser criada de novo
--- assim o arquivo pode ser executado quantas vezes quiser sem dar erro
--- (a mesma procedure tambem esta em scripts/ddl/procedimentos-armazenados)
DROP PROCEDURE IF EXISTS dbo.sp_AssinaturasVencendo;
GO

CREATE PROCEDURE dbo.sp_AssinaturasVencendo
    @data_inicial DATE,
    @data_final   DATE
AS
BEGIN
    SELECT a.nome,
           a.telefone,
           a.email,
           p.nome       AS plano,
           s.valor_mensal,
           s.data_fim   AS vencimento
    FROM Assinatura s
    JOIN Aluno a ON a.id_aluno = s.id_aluno
    JOIN Plano p ON p.id_plano = s.id_plano
    WHERE s.status = 'Ativa'
      AND s.data_fim BETWEEN @data_inicial AND @data_final
    ORDER BY s.data_fim;
END;
GO

--- as datas abaixo foram escolhidas olhando o insert into assinatura, troque para consultar outro periodo
EXEC dbo.sp_AssinaturasVencendo '2026-12-01', '2027-12-31';   --- todas as assinaturas ativas, sao nove
EXEC dbo.sp_AssinaturasVencendo '2026-12-01', '2026-12-31';   --- so dezembro, aparece uma
EXEC dbo.sp_AssinaturasVencendo '2027-01-01', '2027-03-31';   --- primeiro trimestre do ano seguinte, aparecem tres
GO

--- regra de negocio 6: aulas com ocupacao abaixo da media.
--- pergunta: quais aulas estao com ocupacao abaixo da media da academia e quantas vagas ficam sem uso?
--- para que serve: a gestao usa para remanejar horarios com pouca procura, por exemplo juntar duas turmas ou trocar o horario de uma aula.
--- regra: ocupacao e o numero de presencas confirmadas dividido pela capacidade da aula, em percentual, aparece so quem esta abaixo da media de todas as aulas do periodo
--- o trigger tr_presenca_validar nao deixa passar da capacidade, entao as vagas sem uso nunca ficam negativas.
USE Academia;
GO

--- as datas abaixo sao as das aulas do insert into aula: da primeira aula ate a ultima
DECLARE @inicio DATE = '2026-11-02', @fim DATE = '2026-11-21';

WITH ocupacao AS (
    SELECT au.id_aula, au.data_aula, au.horario,
           m.nome AS modalidade, au.capacidade,
           COUNT(p.id_aluno) AS ocupadas,
           ROUND(100.0 * COUNT(p.id_aluno) / au.capacidade, 2) AS pct_ocupacao
    FROM Aula au
    JOIN Modalidade m ON m.id_modalidade = au.id_modalidade
    LEFT JOIN Presenca p ON p.id_aula = au.id_aula AND p.presente = 1
    WHERE au.data_aula BETWEEN @inicio AND @fim
    GROUP BY au.id_aula, au.data_aula, au.horario, m.nome, au.capacidade
)
SELECT id_aula, data_aula, horario, modalidade,
       capacidade, ocupadas,
       capacidade - ocupadas AS vagas_ociosas,
       pct_ocupacao
FROM ocupacao
WHERE pct_ocupacao < (SELECT AVG(pct_ocupacao) FROM ocupacao)
ORDER BY pct_ocupacao, data_aula;
GO
