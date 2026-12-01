USE Academia;
GO

DROP PROCEDURE IF EXISTS dbo.sp_AssinaturasVencendo;
GO

--- lista as assinaturas ativas que vencem dentro do periodo informado (pergunta de negocio 5)
CREATE PROCEDURE dbo.sp_AssinaturasVencendo
    @data_inicial DATE,
    @data_final   DATE
AS
BEGIN
    SET NOCOUNT ON;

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
