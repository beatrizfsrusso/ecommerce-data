
CREATE TABLE categoria (
    id    SERIAL PRIMARY KEY,
    nome  VARCHAR(100) NOT NULL,
    featured BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE usuario (
    id             SERIAL PRIMARY KEY,
    nome           VARCHAR(150) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    senha_hash     VARCHAR(255) NOT NULL,
    cpf            VARCHAR(14)  UNIQUE,
    telefone       VARCHAR(20),
    administrador  BOOLEAN NOT NULL DEFAULT FALSE,
    -- Exclusao logica: apagar a conta marca ativo = FALSE em vez de dar DELETE.
    -- avaliacao, pedido e uso_cupom apontam para usuario(id) sem ON DELETE
    -- CASCADE, entao um DELETE de verdade quebraria a foreign key e levaria
    -- junto o historico de pedidos.
    ativo          BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE cupom (
    id             SERIAL PRIMARY KEY,
    codigo         VARCHAR(50) NOT NULL UNIQUE,
    tipo_desconto  VARCHAR(30) NOT NULL,          -- ex: 'PERCENTUAL' ou 'VALOR_FIXO'
    valor          NUMERIC(10,2) NOT NULL,
    validade       DATE NOT NULL,
    ativo          BOOLEAN NOT NULL DEFAULT TRUE
);


CREATE TABLE produto (
    id                  SERIAL PRIMARY KEY,
    categoria_id        INTEGER NOT NULL,
    nome                VARCHAR(150) NOT NULL,
    descricao           TEXT NOT NULL,
    preco               NUMERIC(10,2) NOT NULL CHECK (preco >= 0),
    quantidade_estoque  INTEGER NOT NULL DEFAULT 0 CHECK (quantidade_estoque >= 0),
    -- Blocos de informacao da pagina do produto (modoUso/ingredientes/sustentabilidade no front).
    modo_uso            TEXT,
    ingredientes        TEXT,
    sustentabilidade    TEXT,
    ativo               BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_produto_categoria
        FOREIGN KEY (categoria_id) REFERENCES categoria (id)
);

-- Variantes de produto (volume, SKU, preco promocional e estoque por volume), derivadas do
-- modelo do front (adminSeed.js). Um produto pode ter varias; o preco/estoque passam a viver
-- na variante. Mantemos produto.preco/quantidade_estoque como espelho da variante principal.
CREATE TABLE produto_variante (
    id                 SERIAL PRIMARY KEY,
    produto_id         INTEGER NOT NULL,
    volume             VARCHAR(50) NOT NULL,
    preco              NUMERIC(10,2) NOT NULL CHECK (preco > 0),
    preco_promocional  NUMERIC(10,2),
    sku                VARCHAR(50) UNIQUE,
    quantidade_estoque INTEGER NOT NULL DEFAULT 0 CHECK (quantidade_estoque >= 0),
    CONSTRAINT fk_produto_variante_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id) ON DELETE CASCADE
);

-- Filtros por caracteristica (area de aplicacao, tipo de pele, tipo de cabelo...): espelham o
-- SEED_FILTER_GROUPS do front. Um produto pode ter varias opcoes do mesmo grupo.
CREATE TABLE grupo_filtro (
    id    SERIAL PRIMARY KEY,
    nome  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE opcao_filtro (
    id        SERIAL PRIMARY KEY,
    grupo_id  INTEGER NOT NULL,
    label     VARCHAR(100) NOT NULL,
    CONSTRAINT fk_opcao_filtro_grupo
        FOREIGN KEY (grupo_id) REFERENCES grupo_filtro (id) ON DELETE CASCADE,
    CONSTRAINT uq_opcao_filtro_grupo_label UNIQUE (grupo_id, label)
);

CREATE TABLE produto_opcao (
    produto_id  INTEGER NOT NULL,
    opcao_id    INTEGER NOT NULL,
    PRIMARY KEY (produto_id, opcao_id),
    CONSTRAINT fk_produto_opcao_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id) ON DELETE CASCADE,
    CONSTRAINT fk_produto_opcao_opcao
        FOREIGN KEY (opcao_id) REFERENCES opcao_filtro (id) ON DELETE CASCADE
);

-- Favoritos do usuario (hoje o front guarda em memoria; aqui vira tabela propria).
CREATE TABLE favorito (
    usuario_id  INTEGER NOT NULL,
    produto_id  INTEGER NOT NULL,
    PRIMARY KEY (usuario_id, produto_id),
    CONSTRAINT fk_favorito_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE,
    CONSTRAINT fk_favorito_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id) ON DELETE CASCADE
);

CREATE TABLE imagem_produto (
    id          SERIAL PRIMARY KEY,
    produto_id  INTEGER NOT NULL,
    caminho     VARCHAR(255) NOT NULL,
    principal   BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_imagem_produto_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id) ON DELETE CASCADE
);

CREATE TABLE avaliacao (
    usuario_id  INTEGER NOT NULL,
    produto_id  INTEGER NOT NULL,
    nota        INTEGER NOT NULL CHECK (nota BETWEEN 1 AND 5),
    descricao   VARCHAR(255) NOT NULL,
    comentario  TEXT,
    data        DATE NOT NULL DEFAULT CURRENT_DATE,
    ativo       BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (usuario_id, produto_id),
    CONSTRAINT fk_avaliacao_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    CONSTRAINT fk_avaliacao_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id)
);


CREATE TABLE endereco (
    id           SERIAL PRIMARY KEY,
    usuario_id   INTEGER NOT NULL,
    cep          VARCHAR(9)   NOT NULL,
    logradouro    VARCHAR(150) NOT NULL,
    numero       VARCHAR(10)  NOT NULL,
    complemento  VARCHAR(100),
    bairro       VARCHAR(100) NOT NULL,
    cidade       VARCHAR(100) NOT NULL,
    estado       VARCHAR(2)   NOT NULL,
    principal    BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_endereco_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE
);

-- Cartoes salvos para o checkout. So o suficiente para exibir/identificar o cartao: o
-- numero completo e o codigo de seguranca nunca chegam ao banco, so os ultimos digitos.
CREATE TABLE cartao (
    id               SERIAL PRIMARY KEY,
    usuario_id       INTEGER NOT NULL,
    bandeira         VARCHAR(30) NOT NULL,
    ultimos_digitos  VARCHAR(4)  NOT NULL,
    titular          VARCHAR(150) NOT NULL,
    validade         VARCHAR(10) NOT NULL,
    CONSTRAINT fk_cartao_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE
);

-- Configuracao chave/valor da loja, lida pelo front em bloco (GET /api/configuracao) e
-- usada em textos institucionais, frete gratis, parcelamento, sugestoes de busca etc.
CREATE TABLE configuracao (
    chave  VARCHAR(60) PRIMARY KEY,
    valor  TEXT NOT NULL
);

CREATE TABLE carrinho (
    id          SERIAL PRIMARY KEY,
    usuario_id  INTEGER NOT NULL UNIQUE,
    -- Cupom escolhido na sacola, antes do checkout (PUT /api/carrinho/cupom).
    cupom_id    INTEGER,
    CONSTRAINT fk_carrinho_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE,
    CONSTRAINT fk_carrinho_cupom
        FOREIGN KEY (cupom_id) REFERENCES cupom (id)
);

-- O item da sacola e uma VARIANTE (volume), nao o produto: o front manda varianteId em
-- todas as chamadas de carrinho. produto_id sai por join com produto_variante.
CREATE TABLE produto_carrinho (
    carrinho_id  INTEGER NOT NULL,
    variante_id  INTEGER NOT NULL,
    quantidade   INTEGER NOT NULL CHECK (quantidade > 0),
    -- Checkbox da sacola: so os itens marcados entram no checkout.
    selecionado  BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (carrinho_id, variante_id),
    CONSTRAINT fk_produto_carrinho_carrinho
        FOREIGN KEY (carrinho_id) REFERENCES carrinho (id) ON DELETE CASCADE,
    CONSTRAINT fk_produto_carrinho_variante
        FOREIGN KEY (variante_id) REFERENCES produto_variante (id)
);



CREATE TABLE pedido (
    id           SERIAL PRIMARY KEY,
    usuario_id   INTEGER NOT NULL,
    endereco_id  INTEGER NOT NULL,
    data_hora    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status           VARCHAR(30) NOT NULL,
    codigo_rastreio  VARCHAR(50),
    valor_frete      NUMERIC(10,2) NOT NULL DEFAULT 0,
    desconto     NUMERIC(10,2) NOT NULL DEFAULT 0,
    valor_total  NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_pedido_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    CONSTRAINT fk_pedido_endereco
        FOREIGN KEY (endereco_id) REFERENCES endereco (id)
);

-- Timeline de rastreio (a tela "Meus pedidos" do front monta os passos a partir daqui).
CREATE TABLE pedido_evento (
    id         SERIAL PRIMARY KEY,
    pedido_id  INTEGER NOT NULL,
    etapa      VARCHAR(20) NOT NULL,       -- 'done' | 'current' | 'pending'
    titulo     VARCHAR(100) NOT NULL,      -- 'Entregue', 'Saiu para entrega', ...
    local      VARCHAR(255),
    data       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_evento_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedido (id) ON DELETE CASCADE
);

-- Tambem por variante: guarda o volume/sku do que foi comprado (snapshot: o preco da
-- variante pode mudar depois, o do pedido nao).
CREATE TABLE produto_pedido (
    pedido_id       INTEGER NOT NULL,
    variante_id     INTEGER NOT NULL,
    quantidade      INTEGER NOT NULL CHECK (quantidade > 0),
    preco_unitario  NUMERIC(10,2) NOT NULL,
    volume          VARCHAR(50),
    sku             VARCHAR(50),
    PRIMARY KEY (pedido_id, variante_id),
    CONSTRAINT fk_produto_pedido_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedido (id) ON DELETE CASCADE,
    CONSTRAINT fk_produto_pedido_variante
        FOREIGN KEY (variante_id) REFERENCES produto_variante (id)
);

CREATE TABLE pagamento (
    id              SERIAL PRIMARY KEY,
    pedido_id       INTEGER NOT NULL UNIQUE,
    metodo          VARCHAR(30) NOT NULL,
    status          VARCHAR(30) NOT NULL,
    valor           NUMERIC(10,2) NOT NULL,
    parcelas        INTEGER NOT NULL DEFAULT 1 CHECK (parcelas >= 1),
    -- PIX: codigo copia-e-cola e vencimento (POST /api/pedidos/{id}/pix renova os dois).
    pix_codigo      VARCHAR(255),
    pix_expira_em   TIMESTAMP,
    data_pagamento  TIMESTAMP NOT NULL,
    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedido (id)
);

CREATE TABLE uso_cupom (
    id_cupom    INTEGER NOT NULL,
    usuario_id  INTEGER NOT NULL,
    pedido_id   INTEGER NOT NULL UNIQUE,
    data_uso    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_cupom, usuario_id),
    CONSTRAINT fk_uso_cupom_cupom
        FOREIGN KEY (id_cupom) REFERENCES cupom (id),
    CONSTRAINT fk_uso_cupom_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    CONSTRAINT fk_uso_cupom_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedido (id)
);



CREATE INDEX idx_produto_categoria   ON produto (categoria_id);
CREATE INDEX idx_imagem_produto      ON imagem_produto (produto_id);
CREATE INDEX idx_avaliacao_produto   ON avaliacao (produto_id);
CREATE INDEX idx_endereco_usuario    ON endereco (usuario_id);
CREATE INDEX idx_pedido_usuario      ON pedido (usuario_id);
CREATE INDEX idx_pedido_endereco     ON pedido (endereco_id);
CREATE INDEX idx_produto_pedido_var  ON produto_pedido (variante_id);
CREATE INDEX idx_produto_carrinho_var ON produto_carrinho (variante_id);
CREATE INDEX idx_cartao_usuario      ON cartao (usuario_id);
CREATE INDEX idx_uso_cupom_usuario   ON uso_cupom (usuario_id);
CREATE INDEX idx_produto_variante    ON produto_variante (produto_id);
CREATE INDEX idx_produto_opcao_opcao ON produto_opcao (opcao_id);
CREATE INDEX idx_pedido_evento_ped   ON pedido_evento (pedido_id);
CREATE INDEX idx_favorito_produto    ON favorito (produto_id);



CREATE VIEW produto_nota_media AS
SELECT
    produto_id,
    ROUND(AVG(nota), 1)  AS media_nota,
    COUNT(*)             AS total_avaliacoes
FROM avaliacao
WHERE ativo = TRUE
GROUP BY produto_id;