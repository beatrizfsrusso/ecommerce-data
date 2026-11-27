
INSERT INTO categoria (nome, featured) VALUES
    ('Limpeza',               TRUE),   -- 1
    ('Tratamento e Nutrição', TRUE),   -- 2
    ('Hidratação',            TRUE),   -- 3
    ('Tonificação',           TRUE),   -- 4
    ('Proteção',              TRUE);   -- 5


-- Senhas em BCrypt (cost 12), geradas com o mesmo jbcrypt que a API usa.
--   admin@fusikos.com  -> admin123
--   os outros tres     -> senha123
INSERT INTO usuario (nome, email, senha_hash, cpf, administrador) VALUES
    ('Administrador Fusikos', 'admin@fusikos.com',   '$2a$12$.yofxLS0vm4aEii.mBSxo.QjMauBMICFrJU.i4zyATadtQpBv7BGi', '000.000.000-00', TRUE),   -- 1
    ('Letícia Almeida',       'leticia@email.com',   '$2a$12$85l8id2N60eozS3H2lIwqehRaxxJLVQEcyBXoZ8s61QjDafSKJEwW', '111.111.111-11', FALSE),  -- 2
    ('Rafael Costa',          'rafael@email.com',    '$2a$12$y0pKgO2QCZwf6BIpdedqqOzOTKMRt0Hsqnble55xAKhjaUdegV6Qi', '222.222.222-22', FALSE),  -- 3
    ('Camila Rocha',          'camila@email.com',    '$2a$12$2UzKeDTuXwc8.YLvV/b82eIyCouKqEQTRPd1XYJreRHpT80modOT.', '333.333.333-33', FALSE);  -- 4


INSERT INTO endereco (usuario_id, cep, logradouro, numero, complemento, bairro, cidade, estado, principal) VALUES
    (2, '60165-081', 'Avenida Beira Mar',        '1200', 'Apto 302', 'Meireles', 'Fortaleza', 'CE', TRUE),   -- 1
    (2, '60175-055', 'Rua Silva Jatahy',         '450',  NULL,       'Aldeota',  'Fortaleza', 'CE', FALSE),  -- 2
    (3, '60115-190', 'Avenida Santos Dumont',    '2500', 'Sala 12',  'Aldeota',  'Fortaleza', 'CE', TRUE),   -- 3
    (4, '60180-000', 'Avenida dos Jangadeiros',  '888',  'Casa',     'Mucuripe', 'Fortaleza', 'CE', TRUE);   -- 4


INSERT INTO produto (categoria_id, nome, descricao, preco, quantidade_estoque, ativo) VALUES
    -- Limpeza (1)
    (1, 'Gel de Limpeza Facial Botânico',       'Gel de limpeza suave com extrato de chá verde, remove impurezas sem ressecar.',          69.90,  80, TRUE),   -- 1
    (1, 'Espuma de Limpeza Suave',              'Espuma cremosa para peles sensíveis, com ativos calmantes de camomila.',                 59.90,  65, TRUE),   -- 2
    (1, 'Água Micelar Calmante',                'Remove maquiagem e impurezas em um só passo, sem necessidade de enxágue.',               79.90,  50, TRUE),   -- 3
    -- Tratamento e Nutrição (2)
    (2, 'Botanica Renewal',                     'Creme noturno regenerador para renovação celular e firmeza.',                           150.00,  40, TRUE),   -- 4
    (2, 'Sérum Vitamina C Radiante',            'Sérum antioxidante que uniformiza o tom e devolve o brilho natural da pele.',           129.90,  35, TRUE),   -- 5
    (2, 'Óleo Nutritivo de Rosa Mosqueta',      'Óleo facial rico em ativos botânicos para nutrição profunda e regeneração.',             98.90,  25, TRUE),   -- 6
    -- Hidratação (3)
    (3, 'Hidratante Facial Aloe e Pepino',      'Hidratação leve com efeito refrescante, ideal para o uso diário.',                       89.90,  90, TRUE),   -- 7
    (3, 'Gel Hidratante Ácido Hialurônico',     'Gel-creme com ácido hialurônico para hidratação intensa e pele preenchida.',            119.90,  45, TRUE),   -- 8
    (3, 'Creme Hidratante Corporal Karité',     'Creme corporal com manteiga de karité para maciez e nutrição prolongada.',               74.90,  70, TRUE),   -- 9
    -- Tonificação (4)
    (4, 'Tônico Facial de Camomila',            'Tônico calmante que equilibra o pH e prepara a pele para os próximos passos.',           64.90,  55, TRUE),   -- 10
    (4, 'Loção Tonificante de Hamamélis',       'Loção adstringente suave que ajuda a refinar os poros.',                                 72.90,   0, TRUE),   -- 11 (sem estoque, para teste)
    -- Proteção (5)
    (5, 'Escudo FPS 50 Diário',                 'Protetor solar facial de toque seco, ligeiro e com alta proteção UVA/UVB.',              99.90, 100, TRUE),   -- 12
    (5, 'Duo Verão: Escudo FPS Diário + Hidratante', 'Kit com protetor solar e hidratante pós-sol. Ligeiro, apaziguante e feito para o verão.', 169.90, 30, TRUE), -- 13 (kit)
    (5, 'Protetor Solar Corporal FPS 30',       'Protetor corporal resistente à água, de rápida absorção.',                               84.90,  60, TRUE),   -- 14
    (2, 'Máscara de Argila Verde',              'Máscara detox com argila verde e ativos botânicos para limpeza profunda.',               54.90,  20, FALSE);  -- 15 (inativo, para teste)


-- 1 variante por produto (volume, preco, estoque e SKU proprios). O preco/estoque espelham o
-- produto atual; quando o back evoluir para multi-variante, basta adicionar linhas aqui.
INSERT INTO produto_variante (produto_id, volume, preco, preco_promocional, sku, quantidade_estoque) VALUES
    (1,  '150 ml',      69.90,  NULL, 'GEL-LIM-150', 80),
    (2,  '150 ml',      59.90,  NULL, 'ESP-LIM-150', 65),
    (3,  '200 ml',      79.90,  NULL, 'AGU-MIC-200', 50),
    (4,  '50 ml',       150.00, NULL, 'BOT-REN-050', 40),
    (5,  '30 ml',       129.90, NULL, 'SER-VIT-030', 35),
    (6,  '30 ml',       98.90,  NULL, 'OLE-ROS-030', 25),
    (7,  '50 ml',       89.90,  NULL, 'HID-ALO-050', 90),
    (8,  '50 ml',       119.90, NULL, 'GEL-HIA-050', 45),
    (9,  '200 ml',      74.90,  NULL, 'CRE-KAR-200', 70),
    (10, '150 ml',      64.90,  NULL, 'TON-CAM-150', 55),
    (11, '150 ml',      72.90,  NULL, 'LOC-HAM-150', 0),
    (12, '50 ml',       99.90,  NULL, 'ESC-FPS-050', 100),
    (13, 'Kit 2 itens', 169.90, NULL, 'DUO-VER-000', 30),
    (14, '200 ml',      84.90,  NULL, 'PRO-COR-200', 60),
    (15, '100 g',       54.90,  NULL, 'MAS-ARG-100', 20);

-- Filtros por caracteristica (espelham o SEED_FILTER_GROUPS do front).
INSERT INTO grupo_filtro (nome) VALUES
    ('Área de aplicação'),          -- 1
    ('Tipo de pele'),               -- 2
    ('Tipo de cabelo');             -- 3

INSERT INTO opcao_filtro (grupo_id, label) VALUES
    (1, 'Corpo'),                   -- 1
    (1, 'Rosto'),                   -- 2
    (1, 'Cabelo'),                  -- 3
    (2, 'Seca'),                    -- 4
    (2, 'Oleosa'),                  -- 5
    (2, 'Mista'),                   -- 6
    (2, 'Normal'),                  -- 7
    (3, 'Liso'),                    -- 8
    (3, 'Ondulado'),                -- 9
    (3, 'Cacheado'),                -- 10
    (3, 'Crespo');                  -- 11

-- Vinculo produto <-> opcao (o `filters` do front). Area para todos; tipo de pele conforme o produto.
INSERT INTO produto_opcao (produto_id, opcao_id) VALUES
    -- area: Rosto (2) e Corpo (1)
    (1, 2), (2, 2), (3, 2), (4, 2), (5, 2), (6, 2), (7, 2), (8, 2), (10, 2), (11, 2), (12, 2), (15, 2),
    (9, 1), (13, 1), (14, 1),
    -- tipo de pele: Seca (4), Oleosa (5), Mista (6), Normal (7)
    (4, 4), (6, 4), (9, 4),
    (1, 5), (2, 5), (10, 5),
    (3, 6), (5, 6), (11, 6), (15, 6),
    (7, 7), (8, 7), (12, 7), (13, 7), (14, 7);

INSERT INTO imagem_produto (produto_id, caminho, principal) VALUES
    (1,  '/imagens/produtos/gel-limpeza-1.jpg',        TRUE),
    (2,  '/imagens/produtos/espuma-limpeza-1.jpg',     TRUE),
    (3,  '/imagens/produtos/agua-micelar-1.jpg',       TRUE),
    (4,  '/imagens/produtos/botanica-renewal-1.jpg',   TRUE),
    (4,  '/imagens/produtos/botanica-renewal-2.jpg',   FALSE),
    (5,  '/imagens/produtos/serum-vitamina-c-1.jpg',   TRUE),
    (5,  '/imagens/produtos/serum-vitamina-c-2.jpg',   FALSE),
    (6,  '/imagens/produtos/oleo-rosa-mosqueta-1.jpg', TRUE),
    (7,  '/imagens/produtos/hidratante-aloe-1.jpg',    TRUE),
    (8,  '/imagens/produtos/gel-hialuronico-1.jpg',    TRUE),
    (9,  '/imagens/produtos/creme-corporal-1.jpg',     TRUE),
    (10, '/imagens/produtos/tonico-camomila-1.jpg',    TRUE),
    (11, '/imagens/produtos/locao-hamamelis-1.jpg',    TRUE),
    (12, '/imagens/produtos/escudo-fps-1.jpg',         TRUE),
    (12, '/imagens/produtos/escudo-fps-2.jpg',         FALSE),
    (13, '/imagens/produtos/duo-verao-1.jpg',          TRUE),
    (14, '/imagens/produtos/protetor-corporal-1.jpg',  TRUE),
    (15, '/imagens/produtos/mascara-argila-1.jpg',     TRUE);


INSERT INTO avaliacao (usuario_id, produto_id, nota, descricao, comentario, data, ativo) VALUES
    (2, 4,  5, 'Excelente produto',  'Acordo com a pele mais firme e macia. Já é o meu favorito.',       '2026-10-09', TRUE),
    (3, 4,  4, 'Muito bom',          'Textura agradável e absorve rápido.',                              '2026-10-11', TRUE),
    (4, 4,  5, 'Amei',               'Resultado visível em poucas semanas de uso.',                      '2026-10-12', TRUE),
    (2, 12, 5, 'Muito leve',         'Não deixa a pele oleosa e dá para usar sob a maquiagem.',          '2026-10-09', TRUE),
    (3, 12, 4, 'Bom protetor',       'Boa proteção, só achei a embalagem pequena.',                      '2026-10-13', TRUE),
    (3, 13, 5, 'Ótimo kit',          'Ótima combinação para o verão, chegou rápido.',                    '2026-10-14', TRUE),
    (3, 1,  4, 'Recomendo',          'Limpa bem e não deixa a pele repuxando.',                          '2026-10-14', TRUE),
    (2, 1,  5, 'Suave e eficiente',  NULL,                                                               '2026-10-10', TRUE),
    (4, 10, 4, 'Cheiro agradável',   NULL,                                                               '2026-10-15', TRUE),
    (2, 5,  5, 'Pele radiante',      'Uniformizou o tom em pouco tempo.',                                '2026-10-13', TRUE),
    (4, 5,  2, 'Avaliação removida', 'Comentário em análise pela moderação.',                            '2026-10-15', FALSE);


INSERT INTO cupom (codigo, tipo_desconto, valor, validade, ativo) VALUES
    ('BEMVINDO10', 'PERCENTUAL', 10.00, '2026-12-31', TRUE),    
    ('VERAO15',    'PERCENTUAL', 15.00, '2026-12-31', TRUE),    
    ('NATAL2025',  'VALOR_FIXO', 20.00, '2025-12-31', FALSE);   


INSERT INTO carrinho (usuario_id) VALUES
    (2),   -- 1: Letícia
    (3);   -- 2: Rafael

INSERT INTO produto_carrinho (carrinho_id, produto_id, quantidade) VALUES
    (1, 5,  1),
    (1, 12, 1),
    (2, 10, 2);

INSERT INTO pedido (usuario_id, endereco_id, data_hora, status, valor_frete, desconto, valor_total) VALUES
    -- 1: Letícia | 150,00 + 99,90                         = 249,90
    (2, 1, '2026-10-05 14:20:00', 'ENTREGUE',              0.00,  0.00, 249.90),
    -- 2: Rafael  | 169,90 + 69,90 = 239,80 - 10% (23,98)  = 215,82
    (3, 3, '2026-10-10 09:10:00', 'ENVIADO',               0.00, 23.98, 215.82),
    -- 3: Camila  | 64,90 + frete 15,00                    = 79,90 (abaixo de R$ 80, paga frete)
    (4, 4, '2026-10-14 18:40:00', 'AGUARDANDO_PAGAMENTO', 15.00,  0.00,  79.90),
    -- 4: Letícia | 89,90 + 119,90 = 209,80 - 15% (31,47)  = 178,33
    (2, 2, '2026-10-12 11:05:00', 'PAGO',                  0.00, 31.47, 178.33),
    -- 5: Rafael  | 84,90                                  = 84,90
    (3, 3, '2026-10-13 20:00:00', 'CANCELADO',             0.00,  0.00,  84.90);

INSERT INTO produto_pedido (pedido_id, produto_id, quantidade, preco_unitario) VALUES
    (1, 4,  1, 150.00),
    (1, 12, 1,  99.90),
    (2, 13, 1, 169.90),
    (2, 1,  1,  69.90),
    (3, 10, 1,  64.90),
    (4, 7,  1,  89.90),
    (4, 8,  1, 119.90),
    (5, 14, 1,  84.90);

INSERT INTO pagamento (pedido_id, metodo, status, valor, data_pagamento) VALUES
    (1, 'PIX',             'APROVADO', 249.90, '2026-10-05 14:22:00'),
    (2, 'CARTAO_CREDITO',  'APROVADO', 215.82, '2026-10-10 09:12:00'),
    (4, 'CARTAO_CREDITO',  'APROVADO', 178.33, '2026-10-12 11:07:00'),
    (5, 'CARTAO_CREDITO',  'RECUSADO',  84.90, '2026-10-13 20:02:00');

INSERT INTO uso_cupom (id_cupom, usuario_id, pedido_id, data_uso) VALUES
    (1, 3, 2, '2026-10-10 09:10:00'),   -- Rafael usou BEMVINDO10 no pedido 2
    (2, 2, 4, '2026-10-12 11:05:00');   -- Letícia usou VERAO15 no pedido 4

-- Telefones dos usuarios de teste.
UPDATE usuario SET telefone = '(85) 99999-0000' WHERE email = 'admin@fusikos.com';
UPDATE usuario SET telefone = '(85) 99999-1111' WHERE email = 'leticia@email.com';
UPDATE usuario SET telefone = '(85) 99999-2222' WHERE email = 'rafael@email.com';
UPDATE usuario SET telefone = '(85) 99999-3333' WHERE email = 'camila@email.com';

-- Codigo de rastreio dos pedidos que ja sairam.
UPDATE pedido SET codigo_rastreio = 'BR987654321SP' WHERE id = 1;
UPDATE pedido SET codigo_rastreio = 'BR123456789SP' WHERE id = 2;

-- Timeline de rastreio de exemplo (pedido 1 entregue, pedido 2 em transito).
INSERT INTO pedido_evento (pedido_id, etapa, titulo, local, data) VALUES
    (1, 'done',    'Entregue',              'Fortaleza, CE', '2026-10-05 15:40:00'),
    (1, 'done',    'Saiu para entrega',     'Fortaleza, CE', '2026-10-05 08:15:00'),
    (1, 'done',    'Saiu da distribuidora', 'São Paulo, SP', '2026-09-30 16:02:00'),
    (2, 'current', 'Saiu para entrega',     'Fortaleza, CE', '2026-10-10 08:02:00'),
    (2, 'done',    'Saiu da distribuidora', 'São Paulo, SP', '2026-10-08 16:02:00');