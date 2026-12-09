# Feira Comunitária da UESB

Repositório de integração do sistema da **Feira Comunitária da UESB**, reunindo o backend (API REST em Java/Javalin + PostgreSQL) e o frontend (aplicação web em Next.js) via Docker Compose.

## Estrutura do repositório

- `feira-uesb-backend/`: submódulo com a API REST (`/api/v1`), scripts SQL de criação do banco, `Dockerfile` e `docker-compose.yml` do backend + PostgreSQL.
- `feira-uesb-frontend/`: submódulo com a interface web em Next.js, `Dockerfile` e `docker-compose.yml` do frontend.
- `docker-compose.yml`: orquestração integrada que importa o backend (`include`) e estende o frontend (`extends`), conectando as aplicações pela rede interna do Docker.
- `seed.sql`: dados iniciais idempotentes para testes e apresentação (organizadores, feirantes, categorias, edições da feira, barracas, produtos, reservas em todos os status e logs de auditoria).

---

## Como rodar com Docker

### Pré-requisitos

- [Git](https://git-scm.com/)
- [Docker](https://docs.docker.com/get-docker/) com **Docker Compose v2.20 ou superior** (necessário para a diretiva `include`)

### 1. Clonar o repositório com os submódulos

```bash
git clone --recurse-submodules https://github.com/OsBacanos/feira-uesb.git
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

### 3. Popular dados iniciais (recomendado para testes e apresentação)

O banco inicia vazio. Como o cadastro de novos organizadores exige autenticação de um organizador existente, execute o script `seed.sql` para popular um cenário completo de demonstração (2 organizadores, 4 feirantes, 6 categorias — 5 ativas e 1 inativa —, 3 edições futuras da feira, 7 barracas em todos os status, 12 produtos, 6 reservas cobrindo todos os status e 4 logs de auditoria):

```bash
docker compose exec -T db psql -U postgres -d feira_comunitaria_uesb < seed.sql
```

O script é idempotente e pode ser executado novamente sem duplicar registros.

**Contas criadas pelo `seed.sql`** (senha padrão de todas as contas: `Admin@123`):

| Perfil | E-mail | Observações para demonstração |
| :--- | :--- | :--- |
| Organizador | `organizador@uesb.edu.br` | Organizador UESB |
| Organizador | `carla.mendes@uesb.edu.br` | Prof. Carla Mendes |
| Feirante | `maria.feirante@uesb.edu.br` | 2 barracas aprovadas: **Sabores do Sertão** (com reservas ativas) e **Cantinho do Café & Caldo** (sem reservas, pronta para testar remoção) |
| Feirante | `joao.feirante@uesb.edu.br` | **Horta Agroecológica Conquista** (`APROVADA`) + **Doceria da Praça** (`PENDENTE`) |
| Feirante | `ana.feirante@uesb.edu.br` | **Ateliê Barro & Fibra** (`APROVADA`) + **Banca de Bijuterias** (`REJEITADA`) |
| Feirante | `lucas.feirante@uesb.edu.br` | **Sucos Naturais do Campus** (`PENDENTE`) |

**Reservas de demonstração criadas pelo `seed.sql`:**

| Código de retirada | Status inicial | Uso sugerido |
| :--- | :--- | :--- |
| `UESB-1001` | `PENDENTE` | Testar **pagamento presencial** ou **cancelamento** (Sabores do Sertão) |
| `UESB-1002` | `PAGA` | Testar **confirmação de retirada** (Sabores do Sertão) |
| `UESB-1003` | `RETIRADA` | Exemplo de fluxo concluído (Horta Agroecológica Conquista) |
| `UESB-1004` | `CANCELADA` | Exemplo de reserva cancelada |
| `UESB-1005` | `EXPIRADA` | Exemplo de reserva expirada |
| `UESB-1006` | `PENDENTE` (vencida) | Expirada automaticamente pelo agendador de expiração do backend |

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

1. Execute o `seed.sql` para carregar o catálogo, contas, barracas, reservas e logs iniciais.
2. Abra o **catálogo público** (`http://localhost:3012/`), filtre por edição ou categoria, visualize um produto e faça uma **reserva** como visitante.
3. Entre como **organizador** (`organizador@uesb.edu.br` / `Admin@123`), **aprove ou rejeite** as barracas pendentes (**Doceria da Praça** e **Sucos Naturais do Campus**) e confira o histórico em **Auditoria**.
4. Entre como **feirante** (`maria.feirante@uesb.edu.br` / `Admin@123`):
   - Em **Minhas barracas**, teste a **remoção** da barraca **Cantinho do Café & Caldo** (sem reservas ativas) ou tente remover **Sabores do Sertão** (bloqueada com erro por possuir reservas ativas).
   - Em **Produtos**, gerencie estoque, preço e visibilidade (há 1 produto inativo de exemplo em **Sabores do Sertão**).
   - Em **Reservas**, registre o **pagamento presencial** ou **cancelamento** da reserva `UESB-1001` (`PENDENTE`) e confirme a **retirada** da reserva `UESB-1002` (`PAGA`).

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
- **Minhas barracas (`/feirante` e `/feirante/nova-barraca`):** visualize suas barracas, solicite participação em uma edição da feira (novas barracas entram com status `PENDENTE` até avaliação da organização) ou **remova** uma barraca que não possua reservas ativas (os produtos vinculados são inativados automaticamente).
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
