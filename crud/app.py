import os
import tkinter as tk
from datetime import datetime
from tkinter import messagebox, ttk

import pyodbc

SERVIDOR = os.getenv("BACKFIT_SERVIDOR", "localhost")
BANCO = os.getenv("BACKFIT_BANCO", "Academia")
USUARIO = os.getenv("BACKFIT_USUARIO", "")
SENHA = os.getenv("BACKFIT_SENHA", "")

GENEROS = {"": None, "Masculino": "M", "Feminino": "F", "Outro": "O"}
GENEROS_INV = {v: k for k, v in GENEROS.items()}

ERROS = {
    "UQ_Aluno_cpf": "Já existe um aluno com este CPF.",
    "UQ_Aluno_email": "Já existe um aluno com este e-mail.",
    "CK_Aluno_cpf": "O CPF deve conter apenas números.",
    "CK_Aluno_email": "E-mail inválido.",
    "CK_Aluno_telefone": "O telefone deve conter apenas números.",
    "CK_Aluno_genero": "Gênero inválido.",
    "CK_Aluno_nasc": "Data de nascimento inválida.",
    "FK_": "Este aluno possui assinaturas, presenças, avaliações ou treinos "
           "e não pode ser excluído. Marque-o como inativo.",
}


def string_conexao():
    drivers = pyodbc.drivers()
    driver = next((d for d in ("ODBC Driver 18 for SQL Server",
                               "ODBC Driver 17 for SQL Server",
                               "SQL Server") if d in drivers), None)
    if driver is None:
        raise RuntimeError("Nenhum driver ODBC do SQL Server foi encontrado.")
    conexao = f"DRIVER={{{driver}}};SERVER={SERVIDOR};DATABASE={BANCO};"
    if USUARIO:
        conexao += f"UID={USUARIO};PWD={SENHA};"
    else:
        conexao += "Trusted_Connection=yes;"
    if driver.startswith("ODBC Driver 18"):
        conexao += "TrustServerCertificate=yes;"
    return conexao


def mensagem_erro(erro):
    texto = str(erro)
    for chave, mensagem in ERROS.items():
        if chave in texto:
            return mensagem
    return texto


class AlunoRepositorio:
    def __init__(self):
        self.conexao = pyodbc.connect(string_conexao(), autocommit=True)

    def listar(self, nome=""):
        cursor = self.conexao.cursor()
        cursor.execute(
            "SELECT id_aluno, nome, cpf, email, data_nascimento, telefone, genero, ativo "
            "FROM Aluno WHERE nome LIKE ? ORDER BY nome",
            f"{nome}%",
        )
        return cursor.fetchall()

    def inserir(self, a):
        cursor = self.conexao.cursor()
        cursor.execute(
            "INSERT INTO Aluno (nome, cpf, email, data_nascimento, telefone, genero, ativo) "
            "OUTPUT INSERTED.id_aluno VALUES (?, ?, ?, ?, ?, ?, ?)",
            a["nome"], a["cpf"], a["email"], a["data_nascimento"],
            a["telefone"], a["genero"], a["ativo"],
        )
        return cursor.fetchone()[0]

    def atualizar(self, id_aluno, a):
        self.conexao.cursor().execute(
            "UPDATE Aluno SET nome = ?, cpf = ?, email = ?, data_nascimento = ?, "
            "telefone = ?, genero = ?, ativo = ? WHERE id_aluno = ?",
            a["nome"], a["cpf"], a["email"], a["data_nascimento"],
            a["telefone"], a["genero"], a["ativo"], id_aluno,
        )

    def excluir(self, id_aluno):
        self.conexao.cursor().execute("DELETE FROM Aluno WHERE id_aluno = ?", id_aluno)


class App(tk.Tk):
    def __init__(self, repositorio):
        super().__init__()
        self.repo = repositorio
        self.id_selecionado = None
        self.title("Back-Fit - Cadastro de Alunos")
        self.geometry("1100x560")
        self.minsize(1000, 480)
        self._montar_tela()
        self.carregar()

    def _montar_tela(self):
        form = ttk.LabelFrame(self, text="Dados do aluno", padding=10)
        form.pack(side="left", fill="y", padx=10, pady=10)

        self.campos = {}
        for linha, (chave, rotulo) in enumerate([
            ("nome", "Nome *"),
            ("cpf", "CPF * (só números)"),
            ("email", "E-mail *"),
            ("data_nascimento", "Nascimento * (dd/mm/aaaa)"),
            ("telefone", "Telefone (só números)"),
        ]):
            ttk.Label(form, text=rotulo).grid(row=linha * 2, column=0, sticky="w")
            entrada = ttk.Entry(form, width=34)
            entrada.grid(row=linha * 2 + 1, column=0, sticky="we", pady=(0, 8))
            self.campos[chave] = entrada

        ttk.Label(form, text="Gênero").grid(row=10, column=0, sticky="w")
        self.genero = ttk.Combobox(form, values=list(GENEROS), state="readonly", width=31)
        self.genero.grid(row=11, column=0, sticky="we", pady=(0, 8))

        self.ativo = tk.BooleanVar(value=True)
        ttk.Checkbutton(form, text="Ativo", variable=self.ativo).grid(row=12, column=0, sticky="w")

        botoes = ttk.Frame(form)
        botoes.grid(row=13, column=0, pady=(16, 0), sticky="we")
        ttk.Button(botoes, text="Novo", command=self.limpar).pack(side="left", expand=True, fill="x")
        ttk.Button(botoes, text="Salvar", command=self.salvar).pack(side="left", expand=True, fill="x", padx=4)
        ttk.Button(botoes, text="Excluir", command=self.excluir).pack(side="left", expand=True, fill="x")

        lista = ttk.Frame(self, padding=(0, 10, 10, 10))
        lista.pack(side="left", fill="both", expand=True)

        busca = ttk.Frame(lista)
        busca.pack(fill="x", pady=(0, 6))
        ttk.Label(busca, text="Buscar por nome:").pack(side="left")
        self.busca = ttk.Entry(busca)
        self.busca.pack(side="left", fill="x", expand=True, padx=6)
        self.busca.bind("<KeyRelease>", lambda _e: self.carregar())

        colunas = {
            "id": ("Id", 35), "nome": ("Nome", 150), "cpf": ("CPF", 95),
            "email": ("E-mail", 190), "nascimento": ("Nascimento", 85),
            "telefone": ("Telefone", 95), "genero": ("Gênero", 55), "ativo": ("Ativo", 45),
        }
        self.tabela = ttk.Treeview(lista, columns=list(colunas), show="headings", selectmode="browse")
        for coluna, (titulo, largura) in colunas.items():
            self.tabela.heading(coluna, text=titulo)
            self.tabela.column(coluna, width=largura, minwidth=largura, anchor="w")
        barra = ttk.Scrollbar(lista, orient="vertical", command=self.tabela.yview)
        self.tabela.configure(yscrollcommand=barra.set)
        self.tabela.pack(side="left", fill="both", expand=True)
        barra.pack(side="left", fill="y")
        self.tabela.bind("<<TreeviewSelect>>", self.selecionar)

    def carregar(self):
        self.tabela.delete(*self.tabela.get_children())
        for a in self.repo.listar(self.busca.get().strip()):
            self.tabela.insert("", "end", iid=a.id_aluno, values=(
                a.id_aluno, a.nome, a.cpf, a.email,
                a.data_nascimento.strftime("%d/%m/%Y"), a.telefone or "",
                a.genero or "", "Sim" if a.ativo else "Não",
            ))

    def selecionar(self, _evento=None):
        selecao = self.tabela.selection()
        if not selecao:
            return
        v = self.tabela.item(selecao[0], "values")
        self.id_selecionado = int(v[0])
        for chave, valor in zip(("nome", "cpf", "email", "data_nascimento", "telefone"), v[1:6]):
            self.campos[chave].delete(0, "end")
            self.campos[chave].insert(0, valor)
        self.genero.set(GENEROS_INV.get(v[6] or None, ""))
        self.ativo.set(v[7] == "Sim")

    def limpar(self):
        self.id_selecionado = None
        for entrada in self.campos.values():
            entrada.delete(0, "end")
        self.genero.set("")
        self.ativo.set(True)
        self.tabela.selection_remove(self.tabela.selection())
        self.campos["nome"].focus()

    def ler_formulario(self):
        dados = {chave: entrada.get().strip() for chave, entrada in self.campos.items()}
        for chave, rotulo in (("nome", "Nome"), ("cpf", "CPF"), ("email", "E-mail"),
                              ("data_nascimento", "Nascimento")):
            if not dados[chave]:
                raise ValueError(f"O campo {rotulo} é obrigatório.")
        dados["cpf"] = "".join(c for c in dados["cpf"] if c.isdigit())
        if len(dados["cpf"]) != 11:
            raise ValueError("O CPF deve ter 11 números.")
        try:
            dados["data_nascimento"] = datetime.strptime(dados["data_nascimento"], "%d/%m/%Y").date()
        except ValueError:
            raise ValueError("Data de nascimento inválida. Use o formato dd/mm/aaaa.")
        dados["telefone"] = "".join(c for c in dados["telefone"] if c.isdigit()) or None
        dados["genero"] = GENEROS[self.genero.get()]
        dados["ativo"] = self.ativo.get()
        return dados

    def salvar(self):
        try:
            dados = self.ler_formulario()
            if self.id_selecionado is None:
                novo_id = self.repo.inserir(dados)
                messagebox.showinfo("Sucesso", f"Aluno cadastrado (id {novo_id}).")
            else:
                self.repo.atualizar(self.id_selecionado, dados)
                messagebox.showinfo("Sucesso", "Aluno atualizado.")
        except ValueError as erro:
            messagebox.showwarning("Atenção", str(erro))
            return
        except pyodbc.Error as erro:
            messagebox.showerror("Erro", mensagem_erro(erro))
            return
        self.limpar()
        self.carregar()

    def excluir(self):
        if self.id_selecionado is None:
            messagebox.showwarning("Atenção", "Selecione um aluno na lista.")
            return
        nome = self.campos["nome"].get()
        if not messagebox.askyesno("Confirmar", f"Excluir o aluno {nome}?"):
            return
        try:
            self.repo.excluir(self.id_selecionado)
        except pyodbc.Error as erro:
            messagebox.showerror("Erro", mensagem_erro(erro))
            return
        messagebox.showinfo("Sucesso", "Aluno excluído.")
        self.limpar()
        self.carregar()


if __name__ == "__main__":
    try:
        repositorio = AlunoRepositorio()
    except Exception as erro:
        raiz = tk.Tk()
        raiz.withdraw()
        messagebox.showerror("Erro de conexão", f"Não foi possível conectar ao banco:\n\n{erro}")
        raise SystemExit(1)
    App(repositorio).mainloop()
