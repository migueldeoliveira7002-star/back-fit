create database Academia
GO
use Academia 
GO
    
CREATE TABLE Aluno (
    id_aluno        INT IDENTITY(1,1) NOT NULL,
    nome            VARCHAR(100) NOT NULL,
    cpf             CHAR(11)     NOT NULL,
    email           VARCHAR(100) NOT NULL,
    data_nascimento DATE         NOT NULL,
    telefone        VARCHAR(11)  NULL,
    genero          CHAR(1)      NULL,
    ativo           BIT          NOT NULL CONSTRAINT DF_Aluno_ativo DEFAULT 1,
    CONSTRAINT PK_Aluno PRIMARY KEY (id_aluno),
    CONSTRAINT UQ_Aluno_cpf   UNIQUE (cpf),
    CONSTRAINT UQ_Aluno_email UNIQUE (email),
    CONSTRAINT CK_Aluno_cpf      CHECK (cpf NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Aluno_email    CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT CK_Aluno_telefone CHECK (telefone IS NULL OR telefone NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Aluno_genero   CHECK (genero IN ('M','F','O')),
    CONSTRAINT CK_Aluno_nasc     CHECK (data_nascimento >= '1900-01-01')
);
GO

USE Academia;
GO

CREATE TABLE Plano (
    id_plano       TINYINT IDENTITY(1,1) NOT NULL,
    nome           VARCHAR(40)  NOT NULL,
    descricao      VARCHAR(100) NULL,
    valor          DECIMAL(7,2) NOT NULL,
    duracao_meses  TINYINT      NOT NULL,
    ativo          BIT          NOT NULL CONSTRAINT DF_Plano_ativo DEFAULT 1,
    CONSTRAINT PK_Plano PRIMARY KEY (id_plano),
    CONSTRAINT UQ_Plano_nome UNIQUE (nome),
    CONSTRAINT CK_Plano_valor   CHECK (valor > 0),
    CONSTRAINT CK_Plano_duracao CHECK (duracao_meses BETWEEN 1 AND 36)
);
GO

USE Academia;
GO

CREATE TABLE Instrutor (
    id_instrutor  SMALLINT IDENTITY(1,1) NOT NULL,
    nome          VARCHAR(100) NOT NULL,
    cpf           CHAR(11)     NOT NULL,
    email         VARCHAR(100) NOT NULL,
    especialidade VARCHAR(40)  NULL,
    telefone      VARCHAR(11)  NULL,
    ativo         BIT          NOT NULL CONSTRAINT DF_Instrutor_ativo DEFAULT 1,
    CONSTRAINT PK_Instrutor PRIMARY KEY (id_instrutor),
    CONSTRAINT UQ_Instrutor_cpf   UNIQUE (cpf),
    CONSTRAINT UQ_Instrutor_email UNIQUE (email),
    CONSTRAINT CK_Instrutor_cpf      CHECK (cpf NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Instrutor_email    CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT CK_Instrutor_telefone CHECK (telefone IS NULL OR telefone NOT LIKE '%[^0-9]%')
);
GO

USE Academia;
GO

CREATE TABLE Modalidade (
    id_modalidade TINYINT IDENTITY(1,1) NOT NULL,
    nome          VARCHAR(40)  NOT NULL,
    descricao     VARCHAR(100) NULL,
    CONSTRAINT PK_Modalidade PRIMARY KEY (id_modalidade),
    CONSTRAINT UQ_Modalidade_nome UNIQUE (nome)
);
GO

USE Academia;
GO

CREATE TABLE Exercicio (
    id_exercicio   SMALLINT IDENTITY(1,1) NOT NULL,
    nome           VARCHAR(50)  NOT NULL,
    grupo_muscular VARCHAR(30)  NOT NULL,
    descricao      VARCHAR(100) NULL,
    CONSTRAINT PK_Exercicio PRIMARY KEY (id_exercicio),
    CONSTRAINT UQ_Exercicio_nome UNIQUE (nome)
);
GO

USE Academia;
GO

CREATE TABLE Assinatura (
    id_assinatura INT IDENTITY(1,1) NOT NULL,
    id_aluno      INT          NOT NULL,
    id_plano      TINYINT      NOT NULL,
    data_inicio   DATE         NOT NULL,
    data_fim      DATE         NOT NULL,
    status        VARCHAR(10)  NOT NULL CONSTRAINT DF_Assinatura_status DEFAULT 'Ativa',
    valor_mensal  DECIMAL(7,2) NOT NULL,
    CONSTRAINT PK_Assinatura PRIMARY KEY (id_assinatura),
    CONSTRAINT FK_Assinatura_Aluno FOREIGN KEY (id_aluno) REFERENCES Aluno(id_aluno),
    CONSTRAINT FK_Assinatura_Plano FOREIGN KEY (id_plano) REFERENCES Plano(id_plano),
    CONSTRAINT CK_Assinatura_status CHECK (status IN ('Ativa','Suspensa','Vencida','Cancelada')),
    CONSTRAINT CK_Assinatura_datas  CHECK (data_fim >= data_inicio),
    CONSTRAINT CK_Assinatura_valor  CHECK (valor_mensal > 0)
);
GO

USE Academia;
GO

CREATE TABLE Pagamento (
    id_pagamento     INT IDENTITY(1,1) NOT NULL,
    id_assinatura    INT          NOT NULL,
    data_pagamento   DATE         NOT NULL,
    valor            DECIMAL(7,2) NOT NULL,
    metodo_pagamento VARCHAR(8)   NOT NULL,
    status           VARCHAR(10)  NOT NULL CONSTRAINT DF_Pagamento_status DEFAULT 'Pendente',
    referencia       VARCHAR(20)  NULL,
    CONSTRAINT PK_Pagamento PRIMARY KEY (id_pagamento),
    CONSTRAINT FK_Pagamento_Assinatura FOREIGN KEY (id_assinatura) REFERENCES Assinatura(id_assinatura),
    CONSTRAINT CK_Pagamento_valor  CHECK (valor > 0),
    CONSTRAINT CK_Pagamento_metodo CHECK (metodo_pagamento IN ('Pix','Credito','Debito','Boleto','Dinheiro')),
    CONSTRAINT CK_Pagamento_status CHECK (status IN ('Pago','Pendente','Atrasado','Estornado'))
);
GO

USE Academia;
GO

CREATE TABLE Aula (
    id_aula       INT IDENTITY(1,1) NOT NULL,
    id_modalidade TINYINT   NOT NULL,
    id_instrutor  SMALLINT  NOT NULL,
    data_aula     DATE      NOT NULL,
    horario       TIME(0)   NOT NULL,
    duracao       TINYINT   NOT NULL,
    capacidade    TINYINT   NOT NULL,
    CONSTRAINT PK_Aula PRIMARY KEY (id_aula),
    CONSTRAINT FK_Aula_Modalidade FOREIGN KEY (id_modalidade) REFERENCES Modalidade(id_modalidade),
    CONSTRAINT FK_Aula_Instrutor  FOREIGN KEY (id_instrutor)  REFERENCES Instrutor(id_instrutor),
    CONSTRAINT CK_Aula_duracao    CHECK (duracao > 0),
    CONSTRAINT CK_Aula_capacidade CHECK (capacidade > 0)
);
GO

USE Academia;
GO

CREATE TABLE Presenca (
    id_presenca INT IDENTITY(1,1) NOT NULL,
    id_aluno    INT NOT NULL,
    id_aula     INT NOT NULL,
    presente    BIT NOT NULL CONSTRAINT DF_Presenca_presente DEFAULT 1,
    CONSTRAINT PK_Presenca PRIMARY KEY (id_presenca),
    CONSTRAINT FK_Presenca_Aluno FOREIGN KEY (id_aluno) REFERENCES Aluno(id_aluno),
    CONSTRAINT FK_Presenca_Aula  FOREIGN KEY (id_aula)  REFERENCES Aula(id_aula),
    CONSTRAINT UQ_Presenca_aluno_aula UNIQUE (id_aluno, id_aula)
);
GO

USE Academia;
GO

CREATE TABLE Avaliacao_Fisica (
    id_avaliacao       INT IDENTITY(1,1) NOT NULL,
    id_aluno           INT          NOT NULL,
    id_instrutor       SMALLINT     NOT NULL,
    data_avaliacao     DATE         NOT NULL,
    peso               DECIMAL(5,2) NOT NULL,
    altura             DECIMAL(4,2) NOT NULL,
    percentual_gordura DECIMAL(5,2) NULL,
    observacoes        VARCHAR(300) NULL,
    CONSTRAINT PK_Avaliacao_Fisica PRIMARY KEY (id_avaliacao),
    CONSTRAINT FK_Avaliacao_Aluno     FOREIGN KEY (id_aluno)     REFERENCES Aluno(id_aluno),
    CONSTRAINT FK_Avaliacao_Instrutor FOREIGN KEY (id_instrutor) REFERENCES Instrutor(id_instrutor),
    CONSTRAINT CK_Avaliacao_peso    CHECK (peso BETWEEN 20 AND 400),
    CONSTRAINT CK_Avaliacao_altura  CHECK (altura BETWEEN 0.50 AND 2.50),
    CONSTRAINT CK_Avaliacao_gordura CHECK (percentual_gordura IS NULL OR percentual_gordura BETWEEN 0 AND 100)
);
GO

USE Academia;
GO

CREATE TABLE Treino (
    id_treino    INT IDENTITY(1,1) NOT NULL,
    id_aluno     INT         NOT NULL,
    id_instrutor SMALLINT    NOT NULL,
    nome         VARCHAR(60) NOT NULL,
    objetivo     VARCHAR(60) NULL,
    data_criacao DATE        NOT NULL CONSTRAINT DF_Treino_data  DEFAULT (CAST(GETDATE() AS DATE)),
    ativo        BIT         NOT NULL CONSTRAINT DF_Treino_ativo DEFAULT 1,
    CONSTRAINT PK_Treino PRIMARY KEY (id_treino),
    CONSTRAINT FK_Treino_Aluno     FOREIGN KEY (id_aluno)     REFERENCES Aluno(id_aluno),
    CONSTRAINT FK_Treino_Instrutor FOREIGN KEY (id_instrutor) REFERENCES Instrutor(id_instrutor)
);
GO

USE Academia;
GO

CREATE TABLE Item_Treino (
    id_item_treino INT IDENTITY(1,1) NOT NULL,
    id_treino      INT          NOT NULL,
    id_exercicio   SMALLINT     NOT NULL,
    series         TINYINT      NOT NULL,
    repeticoes     TINYINT      NOT NULL,
    carga          DECIMAL(5,2) NULL,
    CONSTRAINT PK_Item_Treino PRIMARY KEY (id_item_treino),
    CONSTRAINT FK_Item_Treino_Treino    FOREIGN KEY (id_treino)    REFERENCES Treino(id_treino),
    CONSTRAINT FK_Item_Treino_Exercicio FOREIGN KEY (id_exercicio) REFERENCES Exercicio(id_exercicio),
    CONSTRAINT UQ_Item_Treino UNIQUE (id_treino, id_exercicio),
    CONSTRAINT CK_Item_series     CHECK (series > 0),
    CONSTRAINT CK_Item_repeticoes CHECK (repeticoes > 0),
    CONSTRAINT CK_Item_carga      CHECK (carga IS NULL OR carga >= 0)
);
GO

USE Academia;
GO

DROP FUNCTION IF EXISTS dbo.fn_CalcularIMC;
GO

CREATE FUNCTION dbo.fn_CalcularIMC (@peso DECIMAL(5,2), @altura DECIMAL(4,2))
RETURNS DECIMAL(5,2)
AS
BEGIN
    RETURN CASE
               WHEN @altura IS NULL OR @altura <= 0 THEN NULL
               ELSE CAST(@peso / (@altura * @altura) AS DECIMAL(5,2))
           END;
END;
GO

USE Academia;
GO

DROP TRIGGER IF EXISTS tr_presenca_validar;
GO

CREATE TRIGGER tr_presenca_validar ON Presenca
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN Aluno a ON a.id_aluno = i.id_aluno
               WHERE a.ativo = 0)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'Nao e possivel registrar presenca para aluno inativo.', 1;
    END;

    IF EXISTS (SELECT 1
               FROM Aula au
               WHERE au.id_aula IN (SELECT id_aula FROM inserted)
                 AND (SELECT COUNT(*) FROM Presenca p WHERE p.id_aula = au.id_aula) > au.capacidade)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, 'A aula ja atingiu a capacidade maxima.', 1;
    END;
END;
GO

USE Academia;
GO

DROP PROCEDURE IF EXISTS pr_criar_assinatura;
GO

CREATE PROCEDURE pr_criar_assinatura
    @id_aluno         INT,
    @id_plano         TINYINT,
    @metodo_pagamento VARCHAR(8) = 'Pix',
    @data_inicio      DATE       = NULL,
    @id_assinatura    INT        OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @valor DECIMAL(7,2), @duracao TINYINT;

    SET @data_inicio = ISNULL(@data_inicio, CAST(GETDATE() AS DATE));

    IF NOT EXISTS (SELECT 1 FROM Aluno WHERE id_aluno = @id_aluno AND ativo = 1)
        THROW 50101, 'Aluno inexistente ou inativo.', 1;

    SELECT @valor = valor, @duracao = duracao_meses
    FROM Plano
    WHERE id_plano = @id_plano AND ativo = 1;

    IF @valor IS NULL
        THROW 50102, 'Plano inexistente ou inativo.', 1;

    IF EXISTS (SELECT 1 FROM Assinatura
               WHERE id_aluno = @id_aluno
                 AND status IN ('Ativa', 'Suspensa')
                 AND data_fim >= @data_inicio)
        THROW 50103, 'O aluno ja possui uma assinatura ativa ou suspensa.', 1;

    BEGIN TRANSACTION;

        INSERT INTO Assinatura (id_aluno, id_plano, data_inicio, data_fim, status, valor_mensal)
        VALUES (@id_aluno, @id_plano, @data_inicio,
                DATEADD(MONTH, @duracao, @data_inicio), 'Ativa', @valor);

        SET @id_assinatura = SCOPE_IDENTITY();

        INSERT INTO Pagamento (id_assinatura, data_pagamento, valor, metodo_pagamento, status, referencia)
        VALUES (@id_assinatura, @data_inicio, @valor, @metodo_pagamento, 'Pendente',
                CONCAT('ASS-', @id_assinatura, '-01'));

    COMMIT TRANSACTION;
END;
GO

DROP PROCEDURE IF EXISTS dbo.sp_AssinaturasVencendo;
GO

-- lista as assinaturas ativas que vencem dentro do periodo informado (pergunta de negocio 5)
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

USE Academia;
GO

DROP INDEX IF EXISTS IX_Aluno_nome ON Aluno;
GO

CREATE INDEX IX_Aluno_nome
    ON Aluno (nome);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Assinatura_aluno ON Assinatura;
GO

CREATE INDEX IX_Assinatura_aluno
    ON Assinatura (id_aluno) INCLUDE (status, data_fim);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Assinatura_plano_status ON Assinatura;
GO

CREATE INDEX IX_Assinatura_plano_status
    ON Assinatura (id_plano, status);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Assinatura_status_datafim ON Assinatura;
GO

CREATE INDEX IX_Assinatura_status_datafim
    ON Assinatura (status, data_fim) INCLUDE (id_aluno, id_plano);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Aula_data_horario ON Aula;
GO

CREATE INDEX IX_Aula_data_horario
    ON Aula (data_aula, horario) INCLUDE (id_modalidade, id_instrutor, capacidade);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Aula_instrutor_data ON Aula;
GO

CREATE INDEX IX_Aula_instrutor_data
    ON Aula (id_instrutor, data_aula) INCLUDE (horario, id_modalidade, duracao);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Aula_modalidade ON Aula;
GO

CREATE INDEX IX_Aula_modalidade
    ON Aula (id_modalidade);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Avaliacao_aluno_data ON Avaliacao_Fisica;
GO

CREATE INDEX IX_Avaliacao_aluno_data
    ON Avaliacao_Fisica (id_aluno, data_avaliacao) INCLUDE (peso, altura, percentual_gordura);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Avaliacao_instrutor ON Avaliacao_Fisica;
GO

CREATE INDEX IX_Avaliacao_instrutor
    ON Avaliacao_Fisica (id_instrutor);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Item_Treino_exercicio ON Item_Treino;
GO

CREATE INDEX IX_Item_Treino_exercicio
    ON Item_Treino (id_exercicio);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Pagamento_assinatura ON Pagamento;
GO

CREATE INDEX IX_Pagamento_assinatura
    ON Pagamento (id_assinatura);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Pagamento_status_data ON Pagamento;
GO

CREATE INDEX IX_Pagamento_status_data
    ON Pagamento (status, data_pagamento) INCLUDE (valor, id_assinatura);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Presenca_aluno ON Presenca;
GO

CREATE INDEX IX_Presenca_aluno
    ON Presenca (id_aluno) INCLUDE (presente);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Presenca_aula ON Presenca;
GO

CREATE INDEX IX_Presenca_aula
    ON Presenca (id_aula) INCLUDE (presente);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Treino_aluno_ativo ON Treino;
GO

CREATE INDEX IX_Treino_aluno_ativo
    ON Treino (id_aluno, ativo) INCLUDE (nome);
GO

USE Academia;
GO

DROP INDEX IF EXISTS IX_Treino_instrutor ON Treino;
GO

CREATE INDEX IX_Treino_instrutor
    ON Treino (id_instrutor);
GO

USE Academia;
GO

INSERT INTO Aluno (nome, cpf, email, data_nascimento, telefone, genero, ativo) VALUES
    (N'Ana Beatriz Souza', N'10791931110', N'ana.beatriz.souza@email.com', '1973-06-08', N'48927654321', N'F', 1),
    (N'Bruno Henrique Lima', N'11583862226', N'bruno.henrique.lima@email.com', '1976-11-15', N'48935308642', N'M', 1),
    (N'Camila Ferreira', N'12375793331', N'camila.ferreira@email.com', '1979-04-22', N'48942962963', N'F', 1),
    (N'Daniel Oliveira', N'13167724463', N'daniel.oliveira@email.com', '1982-09-02', N'48950617284', N'M', 1),
    (N'Eduarda Martins', N'13959655525', N'eduarda.martins@email.com', '1985-02-09', N'48958271605', N'F', 1),
    (N'Felipe Rocha', N'14751586610', N'felipe.rocha@email.com', '1988-07-16', N'48965925926', N'M', 1),
    (N'Gabriela Alves', N'15543517742', N'gabriela.alves@email.com', '1991-12-23', N'48973580247', N'F', 1),
    (N'Henrique Costa', N'16335448858', N'henrique.costa@email.com', '1994-05-03', N'48981234568', N'M', 1),
    (N'Isabela Ribeiro', N'17127379963', N'isabela.ribeiro@email.com', '1997-10-10', N'48988888889', N'F', 1),
    (N'João Pedro Santos', N'17919311039', N'joao.pedro.santos@email.com', '2000-03-17', N'48996543210', N'M', 1),
    (N'Karina Mendes', N'18711242124', N'karina.mendes@email.com', '2003-08-24', N'48914197531', N'F', 1),
    (N'Lucas Gabriel Pereira', N'19503173230', N'lucas.gabriel.pereira@email.com', '1971-01-04', N'48921851852', N'M', 1),
    (N'Mariana Barbosa', N'20295104325', N'mariana.barbosa@email.com', '1974-06-11', N'48929506173', N'F', 1),
    (N'Nicolas Cardoso', N'21087035430', N'nicolas.cardoso@email.com', '1977-11-18', N'48937160494', N'M', 1),
    (N'Olívia Teixeira', N'21878966502', N'olivia.teixeira@email.com', '1980-04-25', N'48944814815', N'F', 1),
    (N'Paulo Ricardo Gomes', N'22670897690', N'paulo.ricardo.gomes@email.com', '1983-09-05', N'48952469136', N'M', 1),
    (N'Quézia Araújo', N'23462828711', N'quezia.araujo@email.com', '1986-02-12', N'48960123457', N'F', 1),
    (N'Rafael Moreira', N'24254759827', N'rafael.moreira@email.com', '1989-07-19', N'48967777778', N'M', 1),
    (N'Sabrina Nunes', N'25046690977', N'sabrina.nunes@email.com', '1992-12-26', N'48975432099', N'F', 1),
    (N'Thiago Carvalho', N'25838622008', N'thiago.carvalho@email.com', '1995-05-06', N'48983086420', N'M', 1);
GO

INSERT INTO Plano (nome, descricao, valor, duracao_meses, ativo) VALUES
    (N'Mensal Básico', N'Acesso à musculação em horário comercial', 89.90, 1, 1),
    (N'Mensal Plus', N'Musculação e aulas coletivas', 119.90, 1, 1),
    (N'Mensal Premium', N'Acesso total com avaliação mensal', 149.90, 1, 1),
    (N'Trimestral Básico', N'Musculação, 3 meses', 79.90, 3, 1),
    (N'Trimestral Plus', N'Musculação e aulas coletivas, 3 meses', 109.90, 3, 1),
    (N'Trimestral Premium', N'Acesso total, 3 meses', 139.90, 3, 1),
    (N'Semestral Básico', N'Musculação, 6 meses', 69.90, 6, 1),
    (N'Semestral Plus', N'Musculação e aulas coletivas, 6 meses', 99.90, 6, 1),
    (N'Semestral Premium', N'Acesso total, 6 meses', 129.90, 6, 1),
    (N'Anual Básico', N'Musculação, 12 meses', 59.90, 12, 1),
    (N'Anual Plus', N'Musculação e aulas coletivas, 12 meses', 89.90, 12, 1),
    (N'Anual Premium', N'Acesso total, 12 meses', 119.90, 12, 1),
    (N'Estudante Mensal', N'Desconto para estudantes', 69.90, 1, 1),
    (N'Estudante Semestral', N'Desconto para estudantes, 6 meses', 54.90, 6, 1),
    (N'Melhor Idade Mensal', N'Plano para maiores de 60 anos', 64.90, 1, 1),
    (N'Melhor Idade Anual', N'Plano para maiores de 60 anos, 12 meses', 49.90, 12, 1),
    (N'Casal', N'Plano para duas pessoas', 159.90, 1, 1),
    (N'Família', N'Plano para até quatro pessoas', 219.90, 1, 1),
    (N'Diurno', N'Acesso das 6h às 16h', 74.90, 1, 1),
    (N'Noturno', N'Acesso das 16h às 23h', 84.90, 1, 1);
GO

INSERT INTO Instrutor (nome, cpf, email, especialidade, telefone, ativo) VALUES
    (N'Carlos Eduardo Silva', N'89985041119', N'carlos.eduardo.silva@academia.com', N'Musculação', N'48950370371', 1),
    (N'Fernanda Duarte', N'90776972251', N'fernanda.duarte@academia.com', N'Funcional', N'48958024692', 1),
    (N'Marcelo Batista', N'91568903383', N'marcelo.batista@academia.com', N'Spinning', N'48965679013', 1),
    (N'Patrícia Vieira', N'92360834479', N'patricia.vieira@academia.com', N'Pilates', N'48973333334', 1),
    (N'Rodrigo Azevedo', N'93152765584', N'rodrigo.azevedo@academia.com', N'Crossfit', N'48980987655', 1),
    (N'Juliana Pinto', N'93944696646', N'juliana.pinto@academia.com', N'Yoga', N'48988641976', 1),
    (N'André Luiz Freitas', N'94736627778', N'andre.luiz.freitas@academia.com', N'Boxe', N'48996296297', 1),
    (N'Renata Campos', N'95528558883', N'renata.campos@academia.com', N'Natação', N'48913950618', 1),
    (N'Gustavo Lopes', N'96320489979', N'gustavo.lopes@academia.com', N'Dança', N'48921604939', 1),
    (N'Vanessa Monteiro', N'97112421098', N'vanessa.monteiro@academia.com', N'Alongamento', N'48929259260', 1),
    (N'Leandro Ramos', N'97904352150', N'leandro.ramos@academia.com', N'Hipertrofia', N'48936913581', 1),
    (N'Tatiane Correia', N'98696283201', N'tatiane.correia@academia.com', N'Emagrecimento', N'48944567902', 1),
    (N'Fábio Nogueira', N'99488214325', N'fabio.nogueira@academia.com', N'Reabilitação', N'48952222223', 1),
    (N'Aline Cavalcante', N'10028014510', N'aline.cavalcante@academia.com', N'Treinamento de força', N'48959876544', 1),
    (N'Diego Machado', N'10107207672', N'diego.machado@academia.com', N'HIIT', N'48967530865', 1),
    (N'Priscila Andrade', N'10186400705', N'priscila.andrade@academia.com', N'Muay Thai', N'48975185186', 1),
    (N'Ricardo Fonseca', N'10265593832', N'ricardo.fonseca@academia.com', N'Zumba', N'48982839507', 1),
    (N'Larissa Medeiros', N'10344786994', N'larissa.medeiros@academia.com', N'Ginástica localizada', N'48990493828', 1),
    (N'Márcio Tavares', N'10423980033', N'marcio.tavares@academia.com', N'Corrida', N'48998148149', 0),
    (N'Cláudia Barros', N'10503173274', N'claudia.barros@academia.com', N'Mobilidade', N'48915802470', 1);
GO

INSERT INTO Modalidade (nome, descricao) VALUES
    (N'Musculação', N'Treino com pesos e máquinas'),
    (N'Funcional', N'Circuito de movimentos funcionais'),
    (N'Spinning', N'Ciclismo indoor'),
    (N'Pilates', N'Fortalecimento e postura'),
    (N'Crossfit', N'Treino de alta intensidade'),
    (N'Yoga', N'Flexibilidade e respiração'),
    (N'Boxe', N'Treino de luta com foco em condicionamento'),
    (N'Natação', N'Aulas na piscina'),
    (N'Dança', N'Aula de ritmos variados'),
    (N'Alongamento', N'Mobilidade e relaxamento'),
    (N'HIIT', N'Intervalos de alta intensidade'),
    (N'Muay Thai', N'Arte marcial tailandesa'),
    (N'Zumba', N'Dança fitness'),
    (N'Ginástica Localizada', N'Exercícios por grupo muscular'),
    (N'Corrida', N'Treino de corrida orientado'),
    (N'Mobilidade', N'Ganho de amplitude articular'),
    (N'Abdominal', N'Foco em abdômen e core'),
    (N'Jiu-Jitsu', N'Arte marcial de solo'),
    (N'Step', N'Aula aeróbica com step'),
    (N'Funcional Kids', N'Aula para jovens de 10 a 15 anos');
GO

INSERT INTO Exercicio (nome, grupo_muscular, descricao) VALUES
    (N'Supino reto', N'Peitoral', N'Barra no banco reto'),
    (N'Agachamento livre', N'Pernas', N'Barra nas costas'),
    (N'Levantamento terra', N'Costas', N'Barra no chão'),
    (N'Desenvolvimento ombros', N'Ombros', N'Halteres sentado'),
    (N'Rosca direta', N'Bíceps', N'Barra W'),
    (N'Tríceps testa', N'Tríceps', N'Barra W no banco'),
    (N'Puxada frontal', N'Costas', N'Polia alta'),
    (N'Remada curvada', N'Costas', N'Barra com tronco inclinado'),
    (N'Leg press 45', N'Pernas', N'Máquina leg press'),
    (N'Cadeira extensora', N'Quadríceps', N'Máquina extensora'),
    (N'Mesa flexora', N'Posterior de coxa', N'Máquina flexora'),
    (N'Elevação lateral', N'Ombros', N'Halteres em pé'),
    (N'Abdominal supra', N'Abdômen', N'Solo'),
    (N'Prancha isométrica', N'Abdômen', N'Sustentação no solo'),
    (N'Panturrilha em pé', N'Panturrilha', N'Máquina smith'),
    (N'Crucifixo', N'Peitoral', N'Halteres no banco'),
    (N'Stiff', N'Posterior de coxa', N'Barra'),
    (N'Afundo', N'Pernas', N'Halteres alternados'),
    (N'Barra fixa', N'Costas', N'Peso do corpo'),
    (N'Esteira', N'Cardio', N'Corrida ou caminhada');
GO

INSERT INTO Assinatura (id_aluno, id_plano, data_inicio, data_fim, status, valor_mensal) VALUES
    (1, 8, '2026-10-08', '2027-04-08', N'Ativa', 99.90),
    (2, 15, '2026-09-15', '2026-10-15', N'Vencida', 64.90),
    (3, 2, '2026-08-23', '2026-09-23', N'Vencida', 119.90),
    (4, 9, '2026-07-31', '2027-01-31', N'Cancelada', 129.90),
    (5, 16, '2026-07-08', '2027-07-08', N'Ativa', 49.90),
    (6, 3, '2026-06-15', '2026-07-15', N'Vencida', 149.90),
    (7, 10, '2026-05-23', '2027-05-23', N'Ativa', 59.90),
    (8, 17, '2026-11-10', '2026-12-10', N'Suspensa', 159.90),
    (9, 4, '2026-09-24', '2026-12-24', N'Ativa', 79.90),
    (10, 11, '2026-09-01', '2027-09-01', N'Ativa', 89.90),
    (11, 18, '2026-08-09', '2026-09-09', N'Vencida', 219.90),
    (12, 5, '2026-07-17', '2026-10-17', N'Vencida', 109.90),
    (13, 12, '2026-06-24', '2027-06-24', N'Ativa', 119.90),
    (14, 19, '2026-06-01', '2026-07-01', N'Cancelada', 74.90),
    (15, 6, '2026-10-26', '2027-01-26', N'Ativa', 139.90),
    (16, 13, '2026-10-03', '2026-11-03', N'Vencida', 69.90),
    (17, 20, '2026-09-10', '2026-10-10', N'Vencida', 84.90),
    (18, 7, '2026-08-18', '2027-02-18', N'Ativa', 69.90),
    (19, 14, '2026-07-26', '2027-01-26', N'Ativa', 54.90),
    (20, 1, '2026-07-03', '2026-08-03', N'Vencida', 89.90);
GO

INSERT INTO Pagamento (id_assinatura, data_pagamento, valor, metodo_pagamento, status, referencia) VALUES
    (1, '2026-10-10', 99.90, N'Credito', N'Pago', N'REF-2026-0001'),
    (2, '2026-09-17', 64.90, N'Debito', N'Pago', N'REF-2026-0002'),
    (3, '2026-08-25', 119.90, N'Boleto', N'Pago', N'REF-2026-0003'),
    (4, '2026-08-02', 129.90, N'Dinheiro', N'Estornado', N'REF-2026-0004'),
    (5, '2026-07-10', 49.90, N'Pix', N'Pago', N'REF-2026-0005'),
    (6, '2026-06-17', 149.90, N'Credito', N'Pago', N'REF-2026-0006'),
    (7, '2026-05-25', 59.90, N'Debito', N'Pendente', N'REF-2026-0007'),
    (8, '2026-11-12', 159.90, N'Boleto', N'Atrasado', N'REF-2026-0008'),
    (9, '2026-09-26', 79.90, N'Dinheiro', N'Pago', N'REF-2026-0009'),
    (10, '2026-09-03', 89.90, N'Pix', N'Atrasado', N'REF-2026-0010'),
    (11, '2026-08-11', 219.90, N'Credito', N'Pago', N'REF-2026-0011'),
    (12, '2026-07-19', 109.90, N'Debito', N'Pago', N'REF-2026-0012'),
    (13, '2026-06-26', 119.90, N'Boleto', N'Pago', N'REF-2026-0013'),
    (14, '2026-06-03', 74.90, N'Dinheiro', N'Estornado', N'REF-2026-0014'),
    (15, '2026-10-28', 139.90, N'Pix', N'Pago', N'REF-2026-0015'),
    (16, '2026-10-05', 69.90, N'Credito', N'Pago', N'REF-2026-0016'),
    (17, '2026-09-12', 84.90, N'Debito', N'Pago', N'REF-2026-0017'),
    (18, '2026-08-20', 69.90, N'Boleto', N'Pendente', N'REF-2026-0018'),
    (19, '2026-07-28', 54.90, N'Dinheiro', N'Pago', N'REF-2026-0019'),
    (20, '2026-07-05', 89.90, N'Pix', N'Pago', N'REF-2026-0020');
GO
INSERT INTO Aula (id_modalidade, id_instrutor, data_aula, horario, duracao, capacidade) VALUES
    (1, 1, '2026-11-02', '07:00', 50, 12),
    (2, 2, '2026-11-03', '08:00', 60, 15),
    (3, 3, '2026-11-04', '09:00', 60, 20),
    (4, 4, '2026-11-05', '10:00', 90, 25),
    (5, 5, '2026-11-06', '12:00', 45, 30),
    (6, 6, '2026-11-07', '14:00', 50, 10),
    (7, 7, '2026-11-08', '16:00', 60, 12),
    (8, 8, '2026-11-09', '17:00', 60, 15),
    (9, 9, '2026-11-10', '18:00', 90, 20),
    (10, 10, '2026-11-11', '19:00', 45, 25),
    (11, 11, '2026-11-12', '20:00', 50, 30),
    (12, 12, '2026-11-13', '06:00', 60, 10),
    (13, 13, '2026-11-14', '07:00', 60, 12),
    (14, 14, '2026-11-15', '08:00', 90, 15),
    (15, 15, '2026-11-16', '09:00', 45, 20),
    (16, 16, '2026-11-17', '10:00', 50, 25),
    (17, 17, '2026-11-18', '12:00', 60, 30),
    (18, 18, '2026-11-19', '14:00', 60, 10),
    (19, 17, '2026-11-20', '16:00', 90, 12),
    (20, 20, '2026-11-21', '17:00', 45, 15);
GO

INSERT INTO Presenca (id_aluno, id_aula, presente) VALUES
    (1, 4, 1),
    (2, 7, 1),
    (3, 10, 1),
    (1, 13, 1),
    (5, 16, 0),
    (6, 19, 1),
    (7, 2, 1),
    (8, 5, 1),
    (9, 8, 1),
    (10, 11, 0),
    (11, 14, 1),
    (12, 17, 1),
    (13, 20, 1),
    (7, 3, 1),
    (15, 6, 0),
    (16, 9, 1),
    (17, 12, 1),
    (18, 15, 1),
    (19, 18, 1),
    (20, 1, 0),
    (1, 11, 1),
    (2, 14, 1),
    (3, 17, 0),
    (5, 20, 1),
    (5, 3, 1),
    (6, 6, 1),
    (7, 9, 1),
    (8, 12, 0),
    (9, 15, 1),
    (10, 18, 1),
    (11, 1, 1),
    (12, 4, 1),
    (13, 7, 0),
    (9, 10, 1),
    (15, 13, 1),
    (16, 16, 1),
    (17, 19, 1),
    (18, 2, 0),
    (19, 5, 1),
    (20, 8, 1);
GO

-- Daniel (4) e Nicolas (14) frequentaram aulas e depois cancelaram a assinatura.
-- Eles entram como ativos para que as presencas passem pelo trigger tr_presenca_validar
-- (que bloqueia presenca de aluno inativo) e so agora sao inativados.
UPDATE Aluno SET ativo = 0 WHERE id_aluno IN (4, 14);
GO

INSERT INTO Avaliacao_Fisica (id_aluno, id_instrutor, data_avaliacao, peso, altura, percentual_gordura, observacoes) VALUES
    (1, 4, '2026-01-06', 92.10, 1.62, 25.50, N'Foco em perda de gordura'),
    (2, 7, '2026-02-11', 89.20, 1.69, 18.50, N'Ganho de massa recomendado'),
    (3, 10, '2026-03-16', 86.30, 1.76, 31.50, N'Atenção à postura'),
    (4, 13, '2026-04-21', 83.40, 1.83, 24.50, N'Retorno em 30 dias'),
    (5, 16, '2026-05-26', 80.50, 1.55, 17.50, N'Evolução positiva'),
    (6, 19, '2026-01-04', 77.60, 1.62, 30.50, N'Iniciante, treino leve'),
    (7, 2, '2026-02-09', 74.70, 1.69, 23.50, N'Sem restrições'),
    (8, 5, '2026-03-14', 71.80, 1.76, 16.50, N'Acompanhar pressão arterial'),
    (9, 8, '2026-04-19', 68.90, 1.83, 29.50, N'Meta de definição'),
    (10, 11, '2026-05-24', 65.00, 1.55, 22.50, N'Boa condição geral'),
    (1, 14, '2026-06-06', 89.80, 1.62, 23.70, N'Foco em perda de gordura'),
    (2, 17, '2026-07-11', 86.90, 1.69, 16.70, N'Ganho de massa recomendado'),
    (3, 20, '2026-08-16', 84.00, 1.76, 29.70, N'Atenção à postura'),
    (4, 3, '2026-09-21', 81.10, 1.83, 22.70, N'Retorno em 30 dias'),
    (5, 6, '2026-10-26', 78.20, 1.55, 15.70, N'Evolução positiva'),
    (6, 9, '2026-06-04', 75.30, 1.62, 28.70, N'Iniciante, treino leve'),
    (7, 12, '2026-07-09', 72.40, 1.69, 21.70, N'Sem restrições'),
    (8, 15, '2026-08-14', 69.50, 1.76, 14.70, N'Acompanhar pressão arterial'),
    (9, 18, '2026-09-19', 66.60, 1.83, 27.70, N'Meta de definição'),
    (10, 1, '2026-10-24', 62.70, 1.55, 20.70, N'Boa condição geral');
GO

INSERT INTO Treino (id_aluno, id_instrutor, nome, objetivo, data_criacao, ativo) VALUES
    (1, 4, N'Treino A - Ana', N'Emagrecimento', '2026-02-05', 1),
    (2, 7, N'Treino B - Bruno', N'Condicionamento', '2026-03-09', 1),
    (3, 10, N'Treino C - Camila', N'Reabilitação', '2026-04-13', 1),
    (4, 13, N'Treino D - Daniel', N'Definição', '2026-05-17', 0),
    (5, 16, N'Treino E - Eduarda', N'Ganho de força', '2026-06-21', 1),
    (6, 19, N'Treino A - Felipe', N'Resistência', '2026-07-25', 1),
    (7, 2, N'Treino B - Gabriela', N'Saúde geral', '2026-08-02', 0),
    (8, 5, N'Treino C - Henrique', N'Hipertrofia', '2026-09-06', 1),
    (9, 8, N'Treino D - Isabela', N'Emagrecimento', '2026-10-10', 1),
    (10, 11, N'Treino E - João', N'Condicionamento', '2026-01-14', 1),
    (11, 14, N'Treino A - Karina', N'Reabilitação', '2026-02-18', 1),
    (12, 17, N'Treino B - Lucas', N'Definição', '2026-03-22', 1),
    (13, 20, N'Treino C - Mariana', N'Ganho de força', '2026-04-26', 1),
    (14, 3, N'Treino D - Nicolas', N'Resistência', '2026-05-03', 0),
    (15, 6, N'Treino E - Olívia', N'Saúde geral', '2026-06-07', 1),
    (16, 9, N'Treino A - Paulo', N'Hipertrofia', '2026-07-11', 1),
    (17, 12, N'Treino B - Quézia', N'Emagrecimento', '2026-08-15', 1),
    (18, 15, N'Treino C - Rafael', N'Condicionamento', '2026-09-19', 1),
    (19, 18, N'Treino D - Sabrina', N'Reabilitação', '2026-10-23', 1),
    (20, 1, N'Treino E - Thiago', N'Definição', '2026-01-27', 1);
GO

INSERT INTO Item_Treino (id_treino, id_exercicio, series, repeticoes, carga) VALUES
    (1, 8, 4, 10, 20.00),
    (1, 11, 5, 12, 60.00),
    (1, 14, 3, 15, NULL),
    (2, 15, 5, 12, 40.00),
    (2, 18, 3, 15, 10.00),
    (2, 1, 4, 8, 20.00),
    (3, 2, 3, 15, 60.00),
    (3, 5, 4, 8, 15.00),
    (3, 8, 5, 10, 40.00),
    (4, 9, 4, 8, 10.00),
    (4, 12, 5, 10, 20.00),
    (4, 15, 3, 12, 60.00),
    (5, 16, 5, 10, 12.00),
    (5, 19, 3, 12, NULL),
    (5, 2, 4, 15, 10.00),
    (6, 3, 3, 12, 20.00),
    (6, 6, 4, 15, 60.00),
    (6, 9, 5, 8, 120.00),
    (7, 10, 4, 15, 40.00),
    (7, 13, 5, 8, NULL),
    (7, 16, 3, 10, 20.00),
    (8, 17, 5, 8, 60.00),
    (8, 20, 3, 10, NULL),
    (8, 3, 4, 12, 40.00),
    (9, 4, 3, 10, 10.00),
    (9, 7, 4, 12, 20.00),
    (9, 10, 5, 15, 60.00),
    (10, 11, 4, 12, 30.00),
    (10, 14, 5, 15, NULL),
    (10, 17, 3, 8, 10.00),
    (11, 18, 5, 15, 20.00),
    (11, 1, 3, 8, 60.00),
    (11, 4, 4, 10, 12.00),
    (12, 5, 3, 8, 40.00),
    (12, 8, 4, 10, 10.00),
    (12, 11, 5, 12, 20.00),
    (13, 12, 4, 10, 60.00),
    (13, 15, 5, 12, 40.00),
    (13, 18, 3, 15, 40.00),
    (14, 19, 5, 12, NULL),
    (14, 2, 3, 15, 20.00),
    (14, 5, 4, 8, 60.00),
    (15, 6, 3, 15, 20.00),
    (15, 9, 4, 8, 40.00),
    (15, 12, 5, 10, 10.00),
    (16, 13, 4, 8, NULL),
    (16, 16, 5, 10, 60.00),
    (16, 19, 3, 12, NULL),
    (17, 20, 5, 10, NULL),
    (17, 3, 3, 12, 10.00),
    (17, 6, 4, 15, 20.00),
    (18, 7, 3, 12, 60.00),
    (18, 10, 4, 15, 35.00),
    (18, 13, 5, 8, NULL),
    (19, 14, 4, 15, NULL),
    (19, 17, 5, 8, 20.00),
    (19, 20, 3, 10, NULL),
    (20, 1, 5, 8, 30.00),
    (20, 4, 3, 10, 40.00),
    (20, 7, 4, 12, 10.00);
GO



