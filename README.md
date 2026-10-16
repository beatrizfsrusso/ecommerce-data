# E-commerce Fusikos: Back-end

Back-end do e-commerce de produtos de beleza Fusikos. Este repositório contém a API e o banco de dados PostgreSQL, que roda em Docker.

## Pré-requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado e **aberto** (o ícone da baleia deve estar ativo)
- [Git](https://git-scm.com/)

Para conferir se estão instalados:

```bash
docker --version
docker compose version
git --version
```

## Como rodar o banco de dados

### 1. Clone o repositório

```bash
git clone https://github.com/SEU_USUARIO/ecommerce-backend.git
cd ecommerce-backend
```

### 2. Crie o arquivo `.env`

Copie o modelo e preencha a senha do banco:

```bash
# Windows (PowerShell ou CMD)
copy .env.example .env

# Mac / Linux
cp .env.example .env
```

Abra o `.env` e defina uma senha:

```env
POSTGRES_PASSWORD=sua_senha_aqui
```

> O arquivo `.env` **não vai para o Git**. Cada pessoa cria o seu, e a senha pode ser diferente entre os integrantes.

### 3. Suba o banco

```bash
docker compose up -d
```

Na primeira vez, o Docker baixa a imagem do PostgreSQL e executa automaticamente os scripts da pasta `db/`, em ordem alfabética:

1. `01-schema.sql`: cria as tabelas
2. `02-dados-teste.sql`: insere os dados de exemplo

### 4. Confira se deu certo

Veja se o container está rodando (o status deve ser `Up`):

```bash
docker compose ps
```

Veja se algum script deu erro (não deve aparecer nada):

```bash
docker compose logs db | Select-String "ERROR"     # Windows PowerShell
docker compose logs db | grep ERROR                # Mac / Linux
```

Liste as tabelas (devem aparecer 13):

```bash
docker compose exec db psql -U postgres -d ecommerce -c "\dt"
```

Veja os produtos cadastrados:

```bash
docker compose exec db psql -U postgres -d ecommerce -c "SELECT id, nome, preco FROM produto;"
```

## Dados de conexão

Use estes dados na API ou em um cliente visual (DBeaver, SQLTools, DataGrip):

| Campo   | Valor                        |
|---------|------------------------------|
| Host    | `localhost`                  |
| Porta   | **`5433`**                   |
| Banco   | `ecommerce`                  |
| Usuário | `postgres`                   |
| Senha   | a definida no seu `.env`     |

URL JDBC (Spring Boot, rodando fora do Docker):

```
jdbc:postgresql://localhost:5433/ecommerce
```

> A porta **5433** é a da sua máquina. Dentro do Docker, outros containers acessam o banco pelo host `db` e pela porta `5432`.
> O banco só aceita conexões da própria máquina (`127.0.0.1`).

## Comandos do dia a dia

| O que fazer                                   | Comando                                              |
|-----------------------------------------------|------------------------------------------------------|
| Ligar o banco                                 | `docker compose up -d`                               |
| Desligar (mantém os dados)                    | `docker compose stop`                                |
| Ver os logs                                   | `docker compose logs db`                             |
| Entrar no terminal do banco (sair com `\q`)   | `docker compose exec db psql -U postgres -d ecommerce` |
| **Apagar tudo e recriar do zero**             | `docker compose down -v` e depois `docker compose up -d` |

## Quando o schema mudar

Os scripts da pasta `db/` **só rodam quando o banco é criado do zero**. Se alguém alterar o `01-schema.sql` ou o `02-dados-teste.sql`, quem recebeu a mudança precisa recriar o banco:

```bash
git pull
docker compose down -v
docker compose up -d
```

> ⚠️ O `-v` apaga o volume com os dados. Use apenas em ambiente de desenvolvimento.

## Estrutura do projeto

```
ecommerce-backend/
├── db/
│   ├── 01-schema.sql          # criação das tabelas
│   └── 02-dados-teste.sql     # dados de exemplo
├── docker-compose.yml
├── .env.example               # modelo das variáveis (sem senha real)
├── .gitignore
└── README.md
```

## Tabelas do banco

| Tabela             | Descrição                                          |
|--------------------|----------------------------------------------------|
| `categoria`        | Categorias dos produtos (Limpeza, Hidratação, etc.) |
| `produto`          | Produtos à venda                                   |
| `imagem_produto`   | Imagens de cada produto                            |
| `avaliacao`        | Notas (1 a 5) e comentários dos usuários           |
| `usuario`          | Clientes e administradores                         |
| `endereco`         | Endereços de entrega                               |
| `carrinho`         | Carrinho de cada usuário                           |
| `produto_carrinho` | Itens do carrinho                                  |
| `pedido`           | Pedidos realizados                                 |
| `produto_pedido`   | Itens de cada pedido                               |
| `pagamento`        | Pagamento de cada pedido                           |
| `cupom`            | Cupons de desconto                                 |
| `uso_cupom`        | Registro de uso dos cupons                         |

Também existe a view `produto_nota_media`, que calcula a média das notas e o total de avaliações de cada produto (considera apenas avaliações ativas).

## Problemas comuns

**`Cannot connect to the Docker daemon` ou erro parecido ao rodar `docker compose`**
O Docker Desktop não está aberto. Abra-o, espere iniciar e tente de novo.

**`port is already allocated` ou `address already in use`**
A porta 5433 já está em uso. Troque o número da esquerda em `ports` no `docker-compose.yml` (por exemplo, `"127.0.0.1:5434:5432"`) e use a nova porta nas conexões.

**`\dt` mostra "Did not find any relations"**
Você provavelmente consultou o banco errado. Use `-d ecommerce` no comando. Se mesmo assim estiver vazio, veja o motivo com `docker compose logs db` e recrie com `docker compose down -v` e `docker compose up -d`.

**`ERROR: column "..." does not exist` nos logs**
O `02-dados-teste.sql` usa um nome de coluna diferente do `01-schema.sql`. Os dois arquivos precisam estar sincronizados. Corrija e recrie o banco.

**`password authentication failed`**
A senha do `.env` não é a que foi usada quando o volume foi criado. A senha só é aplicada na criação do banco. Recrie com `docker compose down -v` e `docker compose up -d`.

**Aviso de variável `POSTGRES_PASSWORD` não definida**
O arquivo `.env` não existe ou está em outra pasta. Ele precisa ficar na raiz do projeto, ao lado do `docker-compose.yml`.
