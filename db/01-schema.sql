
CREATE TABLE categoria (
    id    SERIAL PRIMARY KEY,
    nome  VARCHAR(100) NOT NULL
);

CREATE TABLE usuario (
    id             SERIAL PRIMARY KEY,
    nome           VARCHAR(150) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    senha_hash     VARCHAR(255) NOT NULL,
    cpf            VARCHAR(14)  UNIQUE,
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
    ativo               BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_produto_categoria
        FOREIGN KEY (categoria_id) REFERENCES categoria (id)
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

CREATE TABLE carrinho (
    id          SERIAL PRIMARY KEY,
    usuario_id  INTEGER NOT NULL UNIQUE,
    CONSTRAINT fk_carrinho_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id) ON DELETE CASCADE
);

CREATE TABLE produto_carrinho (
    carrinho_id  INTEGER NOT NULL,
    produto_id   INTEGER NOT NULL,
    quantidade   INTEGER NOT NULL CHECK (quantidade > 0),
    PRIMARY KEY (carrinho_id, produto_id),
    CONSTRAINT fk_produto_carrinho_carrinho
        FOREIGN KEY (carrinho_id) REFERENCES carrinho (id) ON DELETE CASCADE,
    CONSTRAINT fk_produto_carrinho_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id)
);



CREATE TABLE pedido (
    id           SERIAL PRIMARY KEY,
    usuario_id   INTEGER NOT NULL,
    endereco_id  INTEGER NOT NULL,
    data_hora    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       VARCHAR(30) NOT NULL,
    valor_frete  NUMERIC(10,2) NOT NULL DEFAULT 0,
    desconto     NUMERIC(10,2) NOT NULL DEFAULT 0,
    valor_total  NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_pedido_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    CONSTRAINT fk_pedido_endereco
        FOREIGN KEY (endereco_id) REFERENCES endereco (id)
);

CREATE TABLE produto_pedido (
    pedido_id       INTEGER NOT NULL,
    produto_id      INTEGER NOT NULL,
    quantidade      INTEGER NOT NULL CHECK (quantidade > 0),
    preco_unitario  NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (pedido_id, produto_id),
    CONSTRAINT fk_produto_pedido_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedido (id) ON DELETE CASCADE,
    CONSTRAINT fk_produto_pedido_produto
        FOREIGN KEY (produto_id) REFERENCES produto (id)
);

CREATE TABLE pagamento (
    id              SERIAL PRIMARY KEY,
    pedido_id       INTEGER NOT NULL UNIQUE,      
    metodo          VARCHAR(30) NOT NULL,
    status          VARCHAR(30) NOT NULL,
    valor           NUMERIC(10,2) NOT NULL,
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
CREATE INDEX idx_produto_pedido_prod ON produto_pedido (produto_id);
CREATE INDEX idx_uso_cupom_usuario   ON uso_cupom (usuario_id);



CREATE VIEW produto_nota_media AS
SELECT
    produto_id,
    ROUND(AVG(nota), 1)  AS media_nota,
    COUNT(*)             AS total_avaliacoes
FROM avaliacao
WHERE ativo = TRUE
GROUP BY produto_id;