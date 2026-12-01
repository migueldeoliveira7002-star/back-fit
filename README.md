# Back-Fit – Sistema de Assinaturas para Academias

Trabalho final da disciplina de **Banco de Dados II**, desenvolvido com base em metodologias ativas de aprendizagem.

O projeto modela o banco de dados de uma academia, tema **Assinatura para academias**. O banco cobre alunos, planos, assinaturas, pagamentos, aulas coletivas, presenças, avaliações físicas e fichas de treino. O SGBD usado é o **Microsoft SQL Server**. O repositório também traz um **CRUD em Python (Tkinter + pyodbc)** para a tabela `Aluno`, com telas de inclusão, edição e exclusão.

---

## Integrantes

| Nome | GitHub |
|------|--------|
| Gabriel Piazza Brembati  | [@gabrielbrembati-design](https://github.com/gabrielbrembati-design) |
| Miguel de Oliveira       | [@migueldeoliveira7002-star](https://github.com/migueldeoliveira7002-star) |
| Pietro Medeiros Pizzetti | [@pizzettipietro](https://github.com/pizzettipietro) |
| Thiago Herther           | [@ta41327-oss](https://github.com/ta41327-oss) |
| Vinícius Teixeira Tuxen  | [@ViniDizel](https://github.com/ViniDizel) |

---

## Estrutura do repositório

```
back-fit/
├── crud/                          # Aplicação CRUD (Python + Tkinter)
│   ├── app.py
│   └── requirements.txt
├── dicionario_dados/              # Dicionário de dados (modelo template1.xlsx)
│   └── dicionario_dados.xlsx
├── modelo_fisico/                 # Diagrama do modelo físico
│   └── modelo_fisico.png
├── relatorio-final/               # Relatório final (PDF, modelo template1.docx)
├── scripts/
│   ├── criar_banco_completo.sql   # Script único: cria o banco, objetos e dados
│   ├── ddl/
│   │   ├── tabelas/               # CREATE DATABASE + 12 tabelas
│   │   ├── indices/               # 16 índices non clustered
│   │   ├── funcoes/               # fn_CalcularIMC
│   │   ├── gatilhos/              # tr_presenca_validar
│   │   └── procedimentos-armazenados/  # pr_criar_assinatura, sp_AssinaturasVencendo
│   └── dml/
│       ├── popula_tabelas.sql     # Carga de dados de exemplo
│       └── regras_de_negocio.sql  # As 6 perguntas de negócio
└── README.md
```

---

## Modelo Físico

O modelo físico foi feito no **[dbdiagram.io](https://dbdiagram.io)** e tem **12 tabelas**.

![Modelo físico](modelo_fisico/modelo_fisico.png)

| # | Tabela | Descrição |
|---|--------|-----------|
| 1 | `Aluno` | Cadastro dos alunos da academia |
| 2 | `Plano` | Planos comercializados (mensal, trimestral, semestral, anual...) |
| 3 | `Instrutor` | Professores e personal trainers |
| 4 | `Modalidade` | Modalidades de aulas coletivas |
| 5 | `Exercicio` | Catálogo de exercícios por grupo muscular |
| 6 | `Assinatura` | Vínculo do aluno com um plano em um período |
| 7 | `Pagamento` | Mensalidades de cada assinatura |
| 8 | `Aula` | Aulas agendadas (modalidade + instrutor + data/horário) |
| 9 | `Presenca` | Presença do aluno em uma aula (resolve o N x N Aluno ↔ Aula) |
| 10 | `Avaliacao_Fisica` | Avaliações físicas feitas pelos instrutores |
| 11 | `Treino` | Ficha de treino do aluno |
| 12 | `Item_Treino` | Exercícios de cada ficha (resolve o N x N Treino ↔ Exercicio) |

### Normalização e decisões de modelagem

- **1ª FN:** todos os atributos são atômicos e não há grupos repetidos. Por exemplo, os exercícios de um treino ficam em `Item_Treino`, não em colunas da tabela `Treino`.
- **2ª FN:** todas as tabelas têm chave primária simples (surrogate `IDENTITY`), então não há dependência parcial.
- **3ª FN:** não há dependências transitivas. Dados de plano, aluno e instrutor ficam só nas tabelas deles e são ligados por FK.
- **Relações N x N:** `Aluno ↔ Aula` foi resolvida pela tabela associativa `Presenca`, e `Treino ↔ Exercicio` pela tabela `Item_Treino`. As duas têm `UNIQUE` composto para impedir duplicidade.
- **Generalização x Especialização:** `Aluno` e `Instrutor` têm atributos parecidos (nome, cpf, email, telefone), mas ficaram em tabelas separadas. Os papéis têm atributos e relacionamentos diferentes, e uma superentidade `Pessoa` só traria joins extras sem ganho para o negócio.
- **Quebra de normalização justificada:** `Assinatura.valor_mensal` repete o valor do plano. Isso é proposital: guarda o **preço contratado no momento da assinatura**, que não pode mudar quando o preço do plano for reajustado.
- **Otimização de tipos:** `TINYINT` para tabelas pequenas (`Plano`, `Modalidade`) e para valores curtos (séries, repetições, capacidade, duração). `SMALLINT` para `Instrutor` e `Exercicio`. `INT` para as tabelas transacionais. `DATE` no lugar de `DATETIME` quando a hora não importa, `TIME(0)` para o horário das aulas, `CHAR(11)` para CPF, `CHAR(1)` para gênero, `BIT` para flags e `DECIMAL` para valores monetários e medidas.
- **Constraints:** o modelo usa as 4 constraints pedidas: `PRIMARY KEY`, `FOREIGN KEY`, `CHECK` (status, valores positivos, formato de CPF/e-mail, faixas de peso/altura) e `DEFAULT` (`ativo = 1`, `status = 'Ativa'/'Pendente'`, `data_criacao = hoje`). Também usa `UNIQUE` em CPF, e-mail e nomes.

---

## Dicionário de Dados

O dicionário de dados é um dos requisitos do projeto. Ele foi feito no modelo `template1.xlsx` e documenta **todas as tabelas e todos os índices** (clustered e non clustered) do modelo físico. Para cada coluna, traz o tipo de dado, o valor mínimo e máximo do tipo, a nulidade, as chaves e as regras.

📄 **Arquivo:** [dicionario_dados/dicionario_dados.xlsx](dicionario_dados/dicionario_dados.xlsx)

Clique no nome de cada tabela para ver as colunas e os índices dela:

<details>
<summary><b>Aluno</b> – Pessoas que frequentam a academia.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_aluno` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador do aluno (IDENTITY). |
| `nome` | varchar(100) | 0 – 100 car. | NOT NULL |  |  | Nome completo. |
| `cpf` | char(11) | 11 car. | NOT NULL |  |  | CPF, apenas números. Valor único. Regra: somente dígitos. |
| `email` | varchar(100) | 0 – 100 car. | NOT NULL |  |  | E-mail de contato (único). Valor único. Regra: formato x@y.z. |
| `data_nascimento` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Data de nascimento. Regra: >= 1900-01-01. |
| `telefone` | varchar(11) | 0 – 11 car. | NULL |  |  | DDD + número. Regra: somente dígitos. |
| `genero` | char(1) | 1 car. | NULL |  |  | Gênero. Regra: M, F ou O. |
| `ativo` | bit | 0 – 1 | NOT NULL |  |  | 1 = ativo, 0 = inativo. Valor padrão: 1. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Aluno` | X |  | X | id_aluno |
| `UQ_Aluno_cpf` |  | X | X | cpf |
| `UQ_Aluno_email` |  | X | X | email |
| `IX_Aluno_nome` |  | X |  | nome |

</details>

<details>
<summary><b>Plano</b> – Catálogo de planos vendidos pela academia.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_plano` | tinyint | 1 – 255 | NOT NULL | X |  | Identificador do plano. |
| `nome` | varchar(40) | 0 – 40 car. | NOT NULL |  |  | Nome comercial do plano. Valor único. |
| `descricao` | varchar(100) | 0 – 100 car. | NULL |  |  | Resumo do que o plano inclui. |
| `valor` | decimal(7,2) | -99.999,99 – 99.999,99 | NOT NULL |  |  | Valor mensal em reais. Regra: > 0. |
| `duracao_meses` | tinyint | 0 – 255 | NOT NULL |  |  | Duração do plano em meses. Regra: entre 1 e 36. |
| `ativo` | bit | 0 – 1 | NOT NULL |  |  | 1 = plano à venda. Valor padrão: 1. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Plano` | X |  | X | id_plano |
| `UQ_Plano_nome` |  | X | X | nome |

</details>

<details>
<summary><b>Instrutor</b> – Profissionais que ministram aulas, avaliações e treinos.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_instrutor` | smallint | 1 – 32.767 | NOT NULL | X |  | Identificador do instrutor. |
| `nome` | varchar(100) | 0 – 100 car. | NOT NULL |  |  | Nome completo. |
| `cpf` | char(11) | 11 car. | NOT NULL |  |  | CPF, apenas números. Valor único. Regra: somente dígitos. |
| `email` | varchar(100) | 0 – 100 car. | NOT NULL |  |  | E-mail corporativo. Valor único. Regra: formato x@y.z. |
| `especialidade` | varchar(40) | 0 – 40 car. | NULL |  |  | Área de atuação. |
| `telefone` | varchar(11) | 0 – 11 car. | NULL |  |  | DDD + número. Regra: somente dígitos. |
| `ativo` | bit | 0 – 1 | NOT NULL |  |  | 1 = em atividade. Valor padrão: 1. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Instrutor` | X |  | X | id_instrutor |
| `UQ_Instrutor_cpf` |  | X | X | cpf |
| `UQ_Instrutor_email` |  | X | X | email |

</details>

<details>
<summary><b>Modalidade</b> – Tipos de aula oferecidos (musculação, spinning, yoga...).</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_modalidade` | tinyint | 1 – 255 | NOT NULL | X |  | Identificador da modalidade. |
| `nome` | varchar(40) | 0 – 40 car. | NOT NULL |  |  | Nome da modalidade. Valor único. |
| `descricao` | varchar(100) | 0 – 100 car. | NULL |  |  | Descrição resumida. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Modalidade` | X |  | X | id_modalidade |
| `UQ_Modalidade_nome` |  | X | X | nome |

</details>

<details>
<summary><b>Exercicio</b> – Catálogo de exercícios usados nas fichas de treino.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_exercicio` | smallint | 1 – 32.767 | NOT NULL | X |  | Identificador do exercício. |
| `nome` | varchar(50) | 0 – 50 car. | NOT NULL |  |  | Nome do exercício. Valor único. |
| `grupo_muscular` | varchar(30) | 0 – 30 car. | NOT NULL |  |  | Grupo muscular trabalhado. |
| `descricao` | varchar(100) | 0 – 100 car. | NULL |  |  | Como executar / equipamento. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Exercicio` | X |  | X | id_exercicio |
| `UQ_Exercicio_nome` |  | X | X | nome |

</details>

<details>
<summary><b>Assinatura</b> – Contrato de um aluno com um plano (N×N Aluno × Plano, com histórico).</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_assinatura` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador da assinatura. |
| `id_aluno` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Aluno contratante. Chave estrangeira para Aluno.id_aluno. |
| `id_plano` | tinyint | 0 – 255 | NOT NULL |  | X | Plano contratado. Chave estrangeira para Plano.id_plano. |
| `data_inicio` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Início da vigência. |
| `data_fim` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Fim da vigência (pode mudar em cancelamento). Regra: >= data_inicio. |
| `status` | varchar(10) | 0 – 10 car. | NOT NULL |  |  | Situação do contrato. Valor padrão: 'Ativa'. Regra: Ativa, Suspensa, Vencida ou Cancelada. |
| `valor_mensal` | decimal(7,2) | -99.999,99 – 99.999,99 | NOT NULL |  |  | Preço do plano NO MOMENTO da contratação (histórico). Regra: > 0. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Assinatura` | X |  | X | id_assinatura |
| `IX_Assinatura_status_datafim` |  | X |  | status, data_fim  (INCLUDE: id_aluno, id_plano) |
| `IX_Assinatura_aluno` |  | X |  | id_aluno  (INCLUDE: status, data_fim) |
| `IX_Assinatura_plano_status` |  | X |  | id_plano, status |

</details>

<details>
<summary><b>Pagamento</b> – Mensalidades cobradas de cada assinatura.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_pagamento` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador do pagamento. |
| `id_assinatura` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Assinatura paga. Chave estrangeira para Assinatura.id_assinatura. |
| `data_pagamento` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Data de pagamento/vencimento. |
| `valor` | decimal(7,2) | -99.999,99 – 99.999,99 | NOT NULL |  |  | Valor efetivamente cobrado. Regra: > 0. |
| `metodo_pagamento` | varchar(8) | 0 – 8 car. | NOT NULL |  |  | Forma de pagamento. Regra: Pix, Credito, Debito, Boleto ou Dinheiro. |
| `status` | varchar(10) | 0 – 10 car. | NOT NULL |  |  | Situação do pagamento. Valor padrão: 'Pendente'. Regra: Pago, Pendente, Atrasado ou Estornado. |
| `referencia` | varchar(20) | 0 – 20 car. | NULL |  |  | Código de referência/comprovante. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Pagamento` | X |  | X | id_pagamento |
| `IX_Pagamento_status_data` |  | X |  | status, data_pagamento  (INCLUDE: valor, id_assinatura) |
| `IX_Pagamento_assinatura` |  | X |  | id_assinatura |

</details>

<details>
<summary><b>Aula</b> – Aulas coletivas agendadas (modalidade + instrutor + data/hora).</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_aula` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador da aula. |
| `id_modalidade` | tinyint | 0 – 255 | NOT NULL |  | X | Modalidade da aula. Chave estrangeira para Modalidade.id_modalidade. |
| `id_instrutor` | smallint | -32.768 – 32.767 | NOT NULL |  | X | Instrutor responsável. Chave estrangeira para Instrutor.id_instrutor. |
| `data_aula` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Dia da aula. |
| `horario` | time(0) | 00:00:00 – 23:59:59 | NOT NULL |  |  | Hora de início. |
| `duracao` | tinyint | 0 – 255 | NOT NULL |  |  | Duração em minutos. Regra: > 0. |
| `capacidade` | tinyint | 0 – 255 | NOT NULL |  |  | Número máximo de alunos (regra do trigger). Regra: > 0. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Aula` | X |  | X | id_aula |
| `IX_Aula_data_horario` |  | X |  | data_aula, horario  (INCLUDE: id_modalidade, id_instrutor, capacidade) |
| `IX_Aula_instrutor_data` |  | X |  | id_instrutor, data_aula  (INCLUDE: horario, id_modalidade, duracao) |
| `IX_Aula_modalidade` |  | X |  | id_modalidade |

</details>

<details>
<summary><b>Presenca</b> – Registro de presença do aluno em uma aula (N×N Aluno × Aula).</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_presenca` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador do registro. |
| `id_aluno` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Aluno. Chave estrangeira para Aluno.id_aluno. |
| `id_aula` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Aula. Chave estrangeira para Aula.id_aula. |
| `presente` | bit | 0 – 1 | NOT NULL |  |  | 1 = compareceu, 0 = faltou. Valor padrão: 1. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Presenca` | X |  | X | id_presenca |
| `UQ_Presenca_aluno_aula` |  | X | X | id_aluno, id_aula |
| `IX_Presenca_aluno` |  | X |  | id_aluno  (INCLUDE: presente) |
| `IX_Presenca_aula` |  | X |  | id_aula  (INCLUDE: presente) |

</details>

<details>
<summary><b>Avaliacao_Fisica</b> – Avaliações físicas periódicas feitas por instrutores.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_avaliacao` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador da avaliação. |
| `id_aluno` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Aluno avaliado. Chave estrangeira para Aluno.id_aluno. |
| `id_instrutor` | smallint | -32.768 – 32.767 | NOT NULL |  | X | Instrutor avaliador. Chave estrangeira para Instrutor.id_instrutor. |
| `data_avaliacao` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Data da avaliação. |
| `peso` | decimal(5,2) | -999,99 – 999,99 | NOT NULL |  |  | Peso em kg. Regra: entre 20 e 400. |
| `altura` | decimal(4,2) | -99,99 – 99,99 | NOT NULL |  |  | Altura em metros. Regra: entre 0,50 e 2,50. |
| `percentual_gordura` | decimal(5,2) | -999,99 – 999,99 | NULL |  |  | % de gordura corporal. Regra: entre 0 e 100. |
| `observacoes` | varchar(300) | 0 – 300 car. | NULL |  |  | Anotações do instrutor. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Avaliacao_Fisica` | X |  | X | id_avaliacao |
| `IX_Avaliacao_aluno_data` |  | X |  | id_aluno, data_avaliacao  (INCLUDE: peso, altura, percentual_gordura) |
| `IX_Avaliacao_instrutor` |  | X |  | id_instrutor |

</details>

<details>
<summary><b>Treino</b> – Ficha de treino de um aluno, criada por um instrutor.</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_treino` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador do treino. |
| `id_aluno` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Aluno dono da ficha. Chave estrangeira para Aluno.id_aluno. |
| `id_instrutor` | smallint | -32.768 – 32.767 | NOT NULL |  | X | Instrutor que montou a ficha. Chave estrangeira para Instrutor.id_instrutor. |
| `nome` | varchar(60) | 0 – 60 car. | NOT NULL |  |  | Nome da ficha (ex.: Treino A). |
| `objetivo` | varchar(60) | 0 – 60 car. | NULL |  |  | Objetivo (hipertrofia, emagrecimento...). |
| `data_criacao` | date | 0001-01-01 – 9999-12-31 | NOT NULL |  |  | Data de criação da ficha. Valor padrão: CAST(GETDATE() AS DATE). |
| `ativo` | bit | 0 – 1 | NOT NULL |  |  | 1 = ficha em uso. Valor padrão: 1. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Treino` | X |  | X | id_treino |
| `IX_Treino_aluno_ativo` |  | X |  | id_aluno, ativo  (INCLUDE: nome) |
| `IX_Treino_instrutor` |  | X |  | id_instrutor |

</details>

<details>
<summary><b>Item_Treino</b> – Exercícios de uma ficha (N×N Treino × Exercicio).</summary>

| Coluna | Tipo | Mín. e máx. | Nulidade | PK | FK | Descrição |
|---|---|---|---|:-:|:-:|---|
| `id_item_treino` | int | 1 – 2.147.483.647 | NOT NULL | X |  | Identificador do item. |
| `id_treino` | int | -2.147.483.648 – 2.147.483.647 | NOT NULL |  | X | Ficha de treino. Chave estrangeira para Treino.id_treino. |
| `id_exercicio` | smallint | -32.768 – 32.767 | NOT NULL |  | X | Exercício prescrito. Chave estrangeira para Exercicio.id_exercicio. |
| `series` | tinyint | 0 – 255 | NOT NULL |  |  | Número de séries. Regra: > 0. |
| `repeticoes` | tinyint | 0 – 255 | NOT NULL |  |  | Repetições por série. Regra: > 0. |
| `carga` | decimal(5,2) | -999,99 – 999,99 | NULL |  |  | Carga em kg (NULL = peso corporal). Regra: >= 0. |

**Índices**

| Índice | Clustered | NonClustered | Unique | Colunas |
|---|:-:|:-:|:-:|---|
| `PK_Item_Treino` | X |  | X | id_item_treino |
| `UQ_Item_Treino` |  | X | X | id_treino, id_exercicio |
| `IX_Item_Treino_exercicio` |  | X |  | id_exercicio |

</details>

<details>
<summary><b>Validação dos tipos</b> – mínimo e máximo de cada tipo comparados com os dados reais, e por que cada tipo foi escolhido</summary>

| Tabela | Coluna | Tipo | Mín. do tipo | Máx. do tipo | Mín. nos dados | Máx. nos dados | Por que este tipo? |
|---|---|---|---|---|---|---|---|
| Aluno | id_aluno | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | INT (até 2,1 bi): sobra espaço; BIGINT gastaria +4 bytes por linha e por FK em 5 tabelas. |
| Aluno | nome | varchar(100) | 0 caracteres | 100 caracteres | 12 car. | 21 car. | Tamanho variável; 100 cobre nomes compostos. |
| Aluno | cpf | char(11) | 11 caracteres | 11 caracteres | 11 car. | 11 car. | Tamanho fixo: CHAR(11) evita os 2 bytes de controle do VARCHAR; máscara fica na aplicação. |
| Aluno | email | varchar(100) | 0 caracteres | 100 caracteres | 22 car. | 31 car. | Tamanho variável. |
| Aluno | data_nascimento | date | 0001-01-01 | 9999-12-31 | 1971-01-04 | 2003-08-24 | Só o dia importa: DATE (3 bytes) em vez de DATETIME (8). |
| Aluno | telefone | varchar(11) | 0 caracteres | 11 caracteres | 11 car. | 11 car. | Máximo de 11 dígitos. |
| Aluno | genero | char(1) | 1 caractere | 1 caractere | 1 car. | 1 car. | Domínio de 1 letra. |
| Aluno | ativo | bit | 0 | 1 | 0 | 1 | Booleano: BIT (1 byte) em vez de INT (4). |
| Plano | id_plano | tinyint | 0 | 255 | 1 | 20 | Catálogo pequeno (máx. 255 planos): TINYINT usa 1 byte, inclusive na FK de Assinatura. |
| Plano | nome | varchar(40) | 0 caracteres | 40 caracteres | 5 car. | 19 car. | Nomes curtos. |
| Plano | descricao | varchar(100) | 0 caracteres | 100 caracteres | 19 car. | 40 car. | Texto curto. |
| Plano | valor | decimal(7,2) | -99.999,99 | 99.999,99 | 49,90 | 219,90 | Até 99.999,99: DECIMAL(7,2) ocupa 5 bytes; DECIMAL(10,2) ocuparia 9. |
| Plano | duracao_meses | tinyint | 0 | 255 | 1 | 12 | Valores de 1 a 36. |
| Plano | ativo | bit | 0 | 1 | 1 | 1 | Booleano. |
| Instrutor | id_instrutor | smallint | -32.768 | 32.767 | 1 | 20 | Equipe de até 32 mil pessoas: SMALLINT (2 bytes) é suficiente. |
| Instrutor | nome | varchar(100) | 0 caracteres | 100 caracteres | 13 car. | 20 car. | Tamanho variável. |
| Instrutor | cpf | char(11) | 11 caracteres | 11 caracteres | 11 car. | 11 car. | Tamanho fixo. |
| Instrutor | email | varchar(100) | 0 caracteres | 100 caracteres | 26 car. | 33 car. | Tamanho variável. |
| Instrutor | especialidade | varchar(40) | 0 caracteres | 40 caracteres | 4 car. | 20 car. | Texto curto. |
| Instrutor | telefone | varchar(11) | 0 caracteres | 11 caracteres | 11 car. | 11 car. | Máximo de 11 dígitos. |
| Instrutor | ativo | bit | 0 | 1 | 0 | 1 | Booleano. |
| Modalidade | id_modalidade | tinyint | 0 | 255 | 1 | 20 | Catálogo pequeno (máx. 255). |
| Modalidade | nome | varchar(40) | 0 caracteres | 40 caracteres | 4 car. | 20 car. | Texto curto. |
| Modalidade | descricao | varchar(100) | 0 caracteres | 100 caracteres | 13 car. | 42 car. | Texto curto. |
| Exercicio | id_exercicio | smallint | -32.768 | 32.767 | 1 | 20 | Catálogo de até 32 mil itens. |
| Exercicio | nome | varchar(50) | 0 caracteres | 50 caracteres | 5 car. | 22 car. | Texto curto. |
| Exercicio | grupo_muscular | varchar(30) | 0 caracteres | 30 caracteres | 6 car. | 17 car. | Texto curto. |
| Exercicio | descricao | varchar(100) | 0 caracteres | 100 caracteres | 4 car. | 26 car. | Texto curto. |
| Assinatura | id_assinatura | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Tabela que cresce a cada renovação. |
| Assinatura | id_aluno | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK referenciada. |
| Assinatura | id_plano | tinyint | 0 | 255 | 1 | 20 | Mesmo tipo da PK referenciada. |
| Assinatura | data_inicio | date | 0001-01-01 | 9999-12-31 | 2026-05-23 | 2026-10-26 | DATE em vez de DATETIME. |
| Assinatura | data_fim | date | 0001-01-01 | 9999-12-31 | 2026-07-01 | 2027-09-01 | DATE. |
| Assinatura | status | varchar(10) | 0 caracteres | 10 caracteres | 5 car. | 9 car. | Domínio fechado de até 9 caracteres. |
| Assinatura | valor_mensal | decimal(7,2) | -99.999,99 | 99.999,99 | 49,90 | 219,90 | Quebra proposital de 3FN: congela o preço mesmo que Plano.valor mude. |
| Pagamento | id_pagamento | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Alto volume (12 por assinatura/ano). |
| Pagamento | id_assinatura | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK. |
| Pagamento | data_pagamento | date | 0001-01-01 | 9999-12-31 | 2026-05-25 | 2026-10-28 | DATE. |
| Pagamento | valor | decimal(7,2) | -99.999,99 | 99.999,99 | 49,90 | 219,90 | Pode diferir do valor_mensal (desconto/juros). |
| Pagamento | metodo_pagamento | varchar(8) | 0 caracteres | 8 caracteres | 3 car. | 8 car. | Domínio fechado curto. |
| Pagamento | status | varchar(10) | 0 caracteres | 10 caracteres | 4 car. | 9 car. | Domínio fechado. |
| Pagamento | referencia | varchar(20) | 0 caracteres | 20 caracteres | 13 car. | 13 car. | Texto curto. |
| Aula | id_aula | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Cresce diariamente. |
| Aula | id_modalidade | tinyint | 0 | 255 | 1 | 20 | Mesmo tipo da PK. |
| Aula | id_instrutor | smallint | -32.768 | 32.767 | 1 | 20 | Mesmo tipo da PK. |
| Aula | data_aula | date | 0001-01-01 | 9999-12-31 | 2026-11-02 | 2026-11-21 | DATE. |
| Aula | horario | time(0) | 00:00:00 | 23:59:59 | 06:00 | 20:00 | TIME(0): 3 bytes, sem frações de segundo. |
| Aula | duracao | tinyint | 0 | 255 | 45 | 90 | Aulas de até 255 minutos. |
| Aula | capacidade | tinyint | 0 | 255 | 10 | 30 | Salas de até 255 alunos. |
| Presenca | id_presenca | int | -2.147.483.648 | 2.147.483.647 | 1 | 40 | Tabela de maior volume do modelo. |
| Presenca | id_aluno | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK. |
| Presenca | id_aula | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK. |
| Presenca | presente | bit | 0 | 1 | 0 | 1 | Booleano. |
| Avaliacao_Fisica | id_avaliacao | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Cresce a cada reavaliação. |
| Avaliacao_Fisica | id_aluno | int | -2.147.483.648 | 2.147.483.647 | 1 | 10 | Mesmo tipo da PK. |
| Avaliacao_Fisica | id_instrutor | smallint | -32.768 | 32.767 | 1 | 20 | Mesmo tipo da PK. |
| Avaliacao_Fisica | data_avaliacao | date | 0001-01-01 | 9999-12-31 | 2026-01-04 | 2026-10-26 | DATE. |
| Avaliacao_Fisica | peso | decimal(5,2) | -999,99 | 999,99 | 62,70 | 92,10 | Até 999,99 kg com 2 casas (5 bytes). |
| Avaliacao_Fisica | altura | decimal(4,2) | -99,99 | 99,99 | 1,55 | 1,83 | Até 99,99 m com 2 casas (5 bytes). |
| Avaliacao_Fisica | percentual_gordura | decimal(5,2) | -999,99 | 999,99 | 14,70 | 31,50 | Faixa 0 a 100 com 2 casas. |
| Avaliacao_Fisica | observacoes | varchar(300) | 0 caracteres | 300 caracteres | 14 car. | 27 car. | Texto livre limitado. |
| Treino | id_treino | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Cresce a cada nova ficha. |
| Treino | id_aluno | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK. |
| Treino | id_instrutor | smallint | -32.768 | 32.767 | 1 | 20 | Mesmo tipo da PK. |
| Treino | nome | varchar(60) | 0 caracteres | 60 caracteres | 14 car. | 19 car. | Texto curto. |
| Treino | objetivo | varchar(60) | 0 caracteres | 60 caracteres | 9 car. | 15 car. | Texto curto. |
| Treino | data_criacao | date | 0001-01-01 | 9999-12-31 | 2026-01-14 | 2026-10-23 | DATE com DEFAULT do dia. |
| Treino | ativo | bit | 0 | 1 | 0 | 1 | Booleano. |
| Item_Treino | id_item_treino | int | -2.147.483.648 | 2.147.483.647 | 1 | 60 | Alto volume (vários por ficha). |
| Item_Treino | id_treino | int | -2.147.483.648 | 2.147.483.647 | 1 | 20 | Mesmo tipo da PK. |
| Item_Treino | id_exercicio | smallint | -32.768 | 32.767 | 1 | 20 | Mesmo tipo da PK. |
| Item_Treino | series | tinyint | 0 | 255 | 3 | 5 | Valores pequenos. |
| Item_Treino | repeticoes | tinyint | 0 | 255 | 8 | 15 | Valores pequenos. |
| Item_Treino | carga | decimal(5,2) | -999,99 | 999,99 | 0,00 | 60,00 | Até 999,99 kg. |

</details>


---

## Scripts SQL

SGBD: **Microsoft SQL Server**. Banco de dados: `Academia`.

- **Script completo (cria tudo de uma vez):** [scripts/criar_banco_completo.sql](scripts/criar_banco_completo.sql)
- **Tabelas:** [scripts/ddl/tabelas](scripts/ddl/tabelas)
- **Índices:** [scripts/ddl/indices](scripts/ddl/indices)
- **Gatilhos:** [scripts/ddl/gatilhos](scripts/ddl/gatilhos)
- **Procedimentos armazenados:** [scripts/ddl/procedimentos-armazenados](scripts/ddl/procedimentos-armazenados)
- **Funções:** [scripts/ddl/funcoes](scripts/ddl/funcoes)
- **DML (carga de dados, 20 linhas por tabela):** [scripts/dml/popula_tabelas.sql](scripts/dml/popula_tabelas.sql)
- **Perguntas de negócio:** [scripts/dml/regras_de_negocio.sql](scripts/dml/regras_de_negocio.sql)

### Objetos programáveis e justificativas

| Tipo | Objeto | Justificativa |
|------|--------|---------------|
| Função | `dbo.fn_CalcularIMC(@peso, @altura)` | Centraliza o cálculo do IMC em um só lugar. Assim ele pode ser reutilizado em qualquer consulta (pergunta 4) sem repetir a fórmula, e trata altura nula ou zero. |
| Trigger | `tr_presenca_validar` (AFTER INSERT, UPDATE em `Presenca`) | Garante regras que uma constraint sozinha não cobre: não deixa registrar presença de **aluno inativo** e não deixa passar da **capacidade máxima** da aula. A regra fica no banco e vale para qualquer aplicação. |
| Stored Procedure | `pr_criar_assinatura` | Faz a contratação de um plano em uma **transação única**: valida aluno e plano, impede duas assinaturas ativas, calcula `data_fim` pela duração do plano, grava a assinatura e gera o primeiro pagamento. Se algo falhar, nada é gravado (`XACT_ABORT`). |
| Stored Procedure | `dbo.sp_AssinaturasVencendo` | Responde a pergunta de negócio 5 com parâmetros de período, para que a recepção a reutilize. |
| Índices | 12 PKs clustered + 16 índices non clustered | Cada pergunta de negócio e as buscas do CRUD têm um índice que as cobre (veja a tabela abaixo). |

### Índices

| Índice | Tabela | Chave | INCLUDE |
|--------|--------|-------|---------|
| `IX_Aluno_nome` | Aluno | `nome` | – |
| `IX_Assinatura_aluno` | Assinatura | `id_aluno` | `status, data_fim` |
| `IX_Assinatura_plano_status` | Assinatura | `id_plano, status` | – |
| `IX_Assinatura_status_datafim` | Assinatura | `status, data_fim` | `id_aluno, id_plano` |
| `IX_Aula_data_horario` | Aula | `data_aula, horario` | `id_modalidade, id_instrutor, capacidade` |
| `IX_Aula_instrutor_data` | Aula | `id_instrutor, data_aula` | `horario, id_modalidade, duracao` |
| `IX_Aula_modalidade` | Aula | `id_modalidade` | – |
| `IX_Avaliacao_aluno_data` | Avaliacao_Fisica | `id_aluno, data_avaliacao` | `peso, altura, percentual_gordura` |
| `IX_Avaliacao_instrutor` | Avaliacao_Fisica | `id_instrutor` | – |
| `IX_Item_Treino_exercicio` | Item_Treino | `id_exercicio` | – |
| `IX_Pagamento_assinatura` | Pagamento | `id_assinatura` | – |
| `IX_Pagamento_status_data` | Pagamento | `status, data_pagamento` | `valor, id_assinatura` |
| `IX_Presenca_aluno` | Presenca | `id_aluno` | `presente` |
| `IX_Presenca_aula` | Presenca | `id_aula` | `presente` |
| `IX_Treino_aluno_ativo` | Treino | `id_aluno, ativo` | `nome` |
| `IX_Treino_instrutor` | Treino | `id_instrutor` | – |

---

## Perguntas de Negócio

Todas estão em [scripts/dml/regras_de_negocio.sql](scripts/dml/regras_de_negocio.sql).

| # | Pergunta | Recursos SQL | Índice usado |
|---|----------|--------------|--------------|
| 1 | Qual foi a receita da academia em cada mês? | CTE, agregação | `IX_Pagamento_status_data` |
| 2 | Quais alunos têm mensalidades em aberto e quanto cada um deve? | JOIN, subconsulta, agregação | `IX_Pagamento_status_data`, `IX_Pagamento_assinatura` |
| 3 | Qual o ranking das modalidades com mais presenças no período? | JOIN, função de janela (`RANK`) | `IX_Aula_data_horario`, `IX_Presenca_aula` |
| 4 | Qual a avaliação física mais recente de cada aluno e o IMC dele? | CTE, função de janela (`ROW_NUMBER`), **função** `fn_CalcularIMC` | `IX_Avaliacao_aluno_data` |
| 5 | Quais alunos têm assinatura ativa vencendo em um período (para renovação)? | **Stored procedure** `sp_AssinaturasVencendo`, JOIN | `IX_Assinatura_status_datafim` |
| 6 | Quais aulas estão com ocupação abaixo da média e quantas vagas ficam sem uso? | CTE, LEFT JOIN, subconsulta (validada pelo **trigger**) | `IX_Aula_data_horario`, `IX_Presenca_aula` |

> As evidências do **plano de execução** (operadores e chaves de índice usados por cada consulta) estão no relatório final.

---

## Código Fonte do CRUD

O CRUD trabalha com a tabela **`Aluno`**, que tem tela de cadastro, edição, exclusão e busca por nome.

- **Linguagem:** Python 3
- **Interface gráfica:** Tkinter / ttk (biblioteca padrão do Python)
- **Acesso a dados:** `pyodbc` com o driver ODBC do SQL Server (17 ou 18)
- **Arquitetura:** classe de repositório (`AlunoRepositorio`) separada da tela, com consultas parametrizadas
- **Validações:** os erros das constraints (`UNIQUE`, `CHECK`, `FOREIGN KEY`) viram mensagens amigáveis para o usuário

Código fonte: [crud/](crud/)

### Passos para execução do CRUD

1. Crie o banco executando o script completo no SQL Server (SSMS ou `sqlcmd`):

   ```powershell
   sqlcmd -S localhost -E -i scripts\criar_banco_completo.sql
   ```

2. Instale as dependências do Python:

   ```powershell
   pip install -r crud\requirements.txt
   ```

3. (Opcional) Configure a conexão por variáveis de ambiente. Sem elas, a aplicação usa `localhost`, o banco `Academia` e a autenticação do Windows:

   ```powershell
   $env:BACKFIT_SERVIDOR = "localhost"
   $env:BACKFIT_BANCO    = "Academia"
   $env:BACKFIT_USUARIO  = "sa"        # deixe vazio para usar autenticação do Windows
   $env:BACKFIT_SENHA    = "sua_senha"
   ```

4. Execute a aplicação:

   ```powershell
   python crud\app.py
   ```

5. Na tela **Back-Fit – Cadastro de Alunos**:
   - **Novo** limpa o formulário. Preencha os campos e clique em **Salvar** para fazer um *INSERT*.
   - Selecione um aluno na lista, altere os dados e clique em **Salvar** para fazer um *UPDATE*.
   - Selecione um aluno e clique em **Excluir** para fazer um *DELETE*. Um aluno com assinaturas ou presenças não pode ser excluído; marque-o como inativo.

---

## Relatório Final

O relatório final, feito no modelo `template1.docx` e exportado em PDF, fica em [relatorio-final/](relatorio-final/).

---

## Referências

- GRUPO BACK-FIT. *Dicionário de dados do modelo físico* (modelo `template1.xlsx`). Disponível em: [dicionario_dados/dicionario_dados.xlsx](dicionario_dados/dicionario_dados.xlsx)
- MICROSOFT. *Documentação do SQL Server – Transact-SQL Reference*. Disponível em: https://learn.microsoft.com/sql/t-sql/language-reference
- MICROSOFT. *CREATE INDEX (Transact-SQL)*. Disponível em: https://learn.microsoft.com/sql/t-sql/statements/create-index-transact-sql
- MICROSOFT. *Tipos de dados (Transact-SQL)*. Disponível em: https://learn.microsoft.com/sql/t-sql/data-types/data-types-transact-sql
- MICROSOFT. *Guia de arquitetura e design de índices do SQL Server*. Disponível em: https://learn.microsoft.com/sql/relational-databases/sql-server-index-design-guide
- MICROSOFT. *Exibir um plano de execução real*. Disponível em: https://learn.microsoft.com/sql/relational-databases/performance/display-an-actual-execution-plan
- DBDIAGRAM.IO. *Ferramenta de modelagem de banco de dados*. Disponível em: https://dbdiagram.io
- PYODBC. *Documentação oficial*. Disponível em: https://github.com/mkleehammer/pyodbc/wiki
- PYTHON SOFTWARE FOUNDATION. *tkinter — Python interface to Tcl/Tk*. Disponível em: https://docs.python.org/3/library/tkinter.html
- SILVA, J. L. *Repositório modelo do projeto de BD II*. Disponível em: https://github.com/jlsilva01/projeto-bd2-satc
- ELMASRI, R.; NAVATHE, S. B. *Sistemas de Banco de Dados*. 7. ed. São Paulo: Pearson, 2018.
