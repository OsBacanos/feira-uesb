# Feira Comunitária da UESB

Repositório de integração do sistema da **Feira Comunitária da UESB**, reunindo o backend (API REST em Java/Javalin + PostgreSQL) e o frontend (aplicação web em Next.js) via Docker Compose.

## Estrutura do repositório

- `feira-uesb-backend/`: submódulo com a API REST (`/api/v1`), scripts SQL de criação do banco, `Dockerfile` e `docker-compose.yml` do backend + PostgreSQL.
- `feira-uesb-frontend/`: submódulo com a interface web em Next.js, `Dockerfile` e `docker-compose.yml` do frontend.
- `docker-compose.yml`: orquestração integrada que importa o backend (`include`) e estende o frontend (`extends`), conectando as aplicações pela rede interna do Docker.
- `seed.sql`: dados iniciais opcionais para testes locais (organizador padrão, categorias e uma edição futura da feira).

---

## Como rodar com Docker

### Pré-requisitos

- [Git](https://git-scm.com/)
- [Docker](https://docs.docker.com/get-docker/) com **Docker Compose v2.20 ou superior** (necessário para a diretiva `include`)

### 1. Clonar o repositório com os submódulos

```bash
git clone --recurse-submodules <URL_DO_REPOSITORIO>
cd feira-uesb
```

Se já tiver clonado sem `--recurse-submodules`, inicialize os submódulos com:

```bash
git submodule update --init --recursive
```

### 2. Subir os serviços

```bash
docker compose up -d --build
```

Na primeira execução, o PostgreSQL executa automaticamente os scripts de criação do esquema (`Script.sql` e `002_catalogo.sql`).

### 3. Popular dados iniciais (recomendado para testes)

O banco inicia vazio. Como o cadastro de novos organizadores exige autenticação de um organizador existente, execute o script `seed.sql` para criar o primeiro organizador, três categorias ativas (`Alimentos`, `Artesanato`, `Bebidas`) e uma edição futura da feira:

```bash
docker compose exec -T db psql -U postgres -d feira_comunitaria_uesb < seed.sql
```

Credenciais do organizador criado pelo `seed.sql`:

- **E-mail:** `organizador@uesb.edu.br`
- **Senha:** `Admin@123`

### 4. Acessar as aplicações

| Serviço | Endereço |
| :--- | :--- |
| Frontend (Web) | `http://localhost:3012` |
| Backend (API REST) | `http://localhost:7070/api/v1` |
| PostgreSQL | `localhost:5432` |

> **Observação:** acesse o frontend por `http://localhost:3012` (ou `127.0.0.1:3012`) para que o navegador aceite o cookie de sessão em HTTP local.

### Variáveis de ambiente opcionais

Você pode sobrescrever a porta do frontend ou a URL da API definindo variáveis de ambiente (ou em um arquivo `.env` na raiz):

- `PORT`: porta pública do frontend (padrão: `3012`).
- `FEIRA_API_URL`: URL da API usada pelo servidor Next.js (padrão: `http://api:7070`).

### Comandos úteis

```bash
# Ver status dos containers
docker compose ps

# Acompanhar logs
docker compose logs -f

# Parar os serviços (mantendo os dados do banco)
docker compose down

# Parar e apagar o volume do banco para reiniciar do zero
docker compose down -v
```

---

## Guia de Usabilidade

A aplicação possui três perfis de uso: **Visitante**, **Feirante** e **Organizador**. Somente **barracas aprovadas** e **produtos ativos** aparecem no catálogo público.

### Fluxo rápido de demonstração

1. Execute o `seed.sql` (ou entre como organizador e cadastre uma data de feira e uma categoria ativa).
2. Acesse `http://localhost:3012/cadastro`, crie uma conta de **feirante** e faça login em `/entrar`.
3. Na área do feirante, clique para **solicitar uma nova barraca** escolhendo a data da feira e a categoria.
4. Entre como **organizador** (`organizador@uesb.edu.br` / `Admin@123`) e **aprove a barraca** na fila de solicitações.
5. Volte à conta do **feirante** e **cadastre produtos** na barraca aprovada.
6. Abra o **catálogo público** (`/`), selecione o produto e faça uma **reserva**.
7. Na área do feirante em **Reservas**, registre o **pagamento presencial** e confirme a **retirada** usando o código gerado na reserva.

---

### 1. Visitante / Consumidor

Não precisa de cadastro para navegar ou reservar produtos:

- **Catálogo (`/`):** exibe os produtos ativos das barracas aprovadas para a edição selecionada (por padrão, a edição de hoje ou a próxima data publicada). Permite filtrar por edição e categoria.
- **Barracas (`/barracas`):** lista todas as barracas aprovadas da edição; ao abrir uma barraca (`/barraca/<id>`), mostra seus produtos disponíveis.
- **Detalhes do produto e reserva (`/produto/<id>`):** exibe preço, descrição e quantidade disponível para reserva. Ao reservar (informando nome, e-mail e quantidade), o estoque é atualizado e o sistema gera:
  - um **identificador da reserva** (para acompanhamento);
  - um **código de retirada** (para apresentar na barraca);
  - um link opcional para o **Checkout demonstrativo de Pix** (`/checkout`), que é apenas uma simulação visual sem cobrança real.
- **Acompanhar reserva (`/reserva`):** permite consultar o status atual (`PENDENTE`, `PAGA`, `RETIRADA`, `CANCELADA` ou `EXPIRADA`) e o prazo de validade informando o identificador da reserva.

### 2. Feirante

- **Cadastro (`/cadastro`):** informe nome completo, e-mail, telefone e senha.
  - *Regra de senha:* entre 8 e 128 caracteres, contendo pelo menos **1 letra maiúscula** e **1 caractere especial** (ex.: `Feira@2026`).
- **Login (`/entrar`):** autentica com e-mail e senha e redireciona para `/feirante`.
- **Minhas barracas (`/feirante` e `/feirante/nova-barraca`):** visualize suas barracas e solicite participação em uma edição da feira. Novas barracas entram com status `PENDENTE` até avaliação da organização.
- **Produtos (`/feirante/produtos` e `/feirante/produtos/novo`):** cadastre novos produtos vinculados às suas barracas, edite preço, estoque, descrição, categoria e link da foto, ou alterne a visibilidade (**Ocultar/Exibir produto**).
- **Reservas (`/feirante/reservas`):** filtre reservas por status ou produto e gerencie a entrega:
  - Em reservas `PENDENTE`: **Registrar pagamento presencial** (muda para `PAGA`) ou **Cancelar reserva** (devolve a quantidade ao estoque).
  - Em reservas `PAGA`: **Confirmar retirada** informando o código de retirada do consumidor (muda para `RETIRADA`).
- **Meu perfil (`/feirante/perfil`):** atualize seus dados cadastrais.

### 3. Organizador

- **Login (`/entrar`):** autentica com e-mail e senha de organizador e redireciona para `/organizador`.
- **Solicitações de barracas (`/organizador`):** lista as barracas pendentes para **aprovar** ou **rejeitar** (com motivo obrigatório em caso de rejeição).
- **Datas da Feira (`/organizador/datas`):** cadastre e atualize as edições/datas da feira.
- **Categorias (`/organizador/categorias`):** crie novas categorias e ative ou desative categorias existentes.
- **Feirantes (`/organizador/feirantes`):** consulte o diretório de feirantes cadastrados e suas respectivas barracas.
- **Organizadores (`/organizador/organizadores` e `/organizador/organizadores/novo`):** liste organizadores e cadastre novas contas de organização.
- **Auditoria (`/organizador/auditoria`):** visualize o histórico de alterações registradas pelo sistema.
- **Meu perfil (`/organizador/perfil`):** atualize seus dados de acesso.
