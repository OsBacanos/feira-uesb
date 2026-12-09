-- Dados iniciais para testes e apresentação da Feira Comunitária da UESB.
-- Senha padrão de todas as contas abaixo: Admin@123
--
-- Organizadores:
--   organizador@uesb.edu.br
--   carla.mendes@uesb.edu.br
--
-- Feirantes:
--   maria.feirante@uesb.edu.br  (barracas aprovadas: Sabores do Sertão [com reservas] e Cantinho do Café & Caldo [sem reservas, pronta para testar remoção])
--   joao.feirante@uesb.edu.br   (barraca aprovada + barraca pendente de aprovação)
--   ana.feirante@uesb.edu.br    (barraca aprovada + barraca rejeitada)
--   lucas.feirante@uesb.edu.br  (barraca pendente de aprovação)
--
-- Códigos de retirada das reservas de demonstração:
--   UESB-1001 -> PENDENTE (Sabores do Sertão - ideal para testar pagamento presencial ou cancelamento)
--   UESB-1002 -> PAGA     (Sabores do Sertão - ideal para testar confirmação de retirada)
--   UESB-1003 -> RETIRADA (Horta Agroecológica Conquista)
--   UESB-1004 -> CANCELADA
--   UESB-1005 -> EXPIRADA
--   UESB-1006 -> PENDENTE já vencida (será expirada automaticamente pelo scheduler)

BEGIN;

-- ---------------------------------
-- ORGANIZADORES
-- ---------------------------------

INSERT INTO feira_uesb.organizador (organizador_id, nome, email, senha_hash)
VALUES
    (
        '10000000-0000-4000-8000-000000000001',
        'Organizador UESB',
        'organizador@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg='
    ),
    (
        '10000000-0000-4000-8000-000000000002',
        'Prof. Carla Mendes',
        'carla.mendes@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg='
    )
ON CONFLICT (email) DO NOTHING;

-- ---------------------------------
-- FEIRANTES
-- ---------------------------------

INSERT INTO feira_uesb.feirante (user_id, nome, email, senha_hash, telefone)
VALUES
    (
        '20000000-0000-4000-8000-000000000001',
        'Maria das Graças',
        'maria.feirante@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg=',
        '(77) 99911-2233'
    ),
    (
        '20000000-0000-4000-8000-000000000002',
        'João Pedro Silva',
        'joao.feirante@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg=',
        '(77) 99922-3344'
    ),
    (
        '20000000-0000-4000-8000-000000000003',
        'Ana Beatriz Costa',
        'ana.feirante@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg=',
        '(77) 99933-4455'
    ),
    (
        '20000000-0000-4000-8000-000000000004',
        'Lucas Oliveira',
        'lucas.feirante@uesb.edu.br',
        'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg=',
        '(77) 99944-5566'
    )
ON CONFLICT (email) DO NOTHING;

-- ---------------------------------
-- CATEGORIAS
-- ---------------------------------

INSERT INTO feira_uesb.categoria (nome, ativa)
SELECT c.nome, c.ativa::feira_uesb.status_categoria
FROM (
    VALUES
        ('Alimentos', 'ATIVA'),
        ('Artesanato', 'ATIVA'),
        ('Bebidas', 'ATIVA'),
        ('Hortifrúti Orgânico', 'ATIVA'),
        ('Doces e Bolos', 'ATIVA'),
        ('Vestuário', 'INATIVA')
) AS c(nome, ativa)
WHERE NOT EXISTS (
    SELECT 1 FROM feira_uesb.categoria existing WHERE existing.nome = c.nome
);

-- ---------------------------------
-- EDIÇÕES DA FEIRA
-- ---------------------------------

INSERT INTO feira_uesb.edicao_feira (edicao_feira_id, data_realizacao)
VALUES
    ('30000000-0000-4000-8000-000000000001', (CURRENT_DATE + INTERVAL '7 days')::timestamptz),
    ('30000000-0000-4000-8000-000000000002', (CURRENT_DATE + INTERVAL '21 days')::timestamptz),
    ('30000000-0000-4000-8000-000000000003', (CURRENT_DATE + INTERVAL '35 days')::timestamptz)
ON CONFLICT (edicao_feira_id) DO NOTHING;

-- ---------------------------------
-- BARRACAS
-- ---------------------------------

INSERT INTO feira_uesb.barraca (
    barraca_id, feirante_id, edicao_id, categoria_id, organizador_id,
    nome, descricao, foto_url, status, motivo_rejeicao
)
VALUES
    (
        '40000000-0000-4000-8000-000000000001',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'maria.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Alimentos' LIMIT 1),
        (SELECT organizador_id FROM feira_uesb.organizador WHERE email = 'organizador@uesb.edu.br'),
        'Sabores do Sertão',
        'Comidas típicas da região preparadas artesanalmente: beiju de tapioca, bolo de aipim e queijo coalho.',
        '',
        'APROVADA',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000002',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'maria.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Bebidas' LIMIT 1),
        (SELECT organizador_id FROM feira_uesb.organizador WHERE email = 'organizador@uesb.edu.br'),
        'Cantinho do Café & Caldo',
        'Café coado na hora da Chapada Diamantina e caldo de cana fresco.',
        '',
        'APROVADA',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000003',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'joao.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Hortifrúti Orgânico' LIMIT 1),
        (SELECT organizador_id FROM feira_uesb.organizador WHERE email = 'organizador@uesb.edu.br'),
        'Horta Agroecológica Conquista',
        'Hortaliças sem agrotóxicos, mel silvestre e ovos caipiras direto da agricultura familiar.',
        '',
        'APROVADA',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000004',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'ana.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Artesanato' LIMIT 1),
        (SELECT organizador_id FROM feira_uesb.organizador WHERE email = 'carla.mendes@uesb.edu.br'),
        'Ateliê Barro & Fibra',
        'Cerâmica artesanal, ecobags bordadas à mão e acessórios em macramê produzidos por artesãs locais.',
        '',
        'APROVADA',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000005',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'joao.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Doces e Bolos' LIMIT 1),
        NULL,
        'Doceria da Praça',
        'Doces caseiros de leite, cocadas cremosas e bolos regionais.',
        '',
        'PENDENTE',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000006',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'lucas.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Bebidas' LIMIT 1),
        NULL,
        'Sucos Naturais do Campus',
        'Sucos naturais de umbu, maracujá do mato e acerola feitos na hora.',
        '',
        'PENDENTE',
        NULL
    ),
    (
        '40000000-0000-4000-8000-000000000007',
        (SELECT user_id FROM feira_uesb.feirante WHERE email = 'ana.feirante@uesb.edu.br'),
        (SELECT edicao_feira_id FROM feira_uesb.edicao_feira ORDER BY data_realizacao ASC LIMIT 1),
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Artesanato' LIMIT 1),
        (SELECT organizador_id FROM feira_uesb.organizador WHERE email = 'organizador@uesb.edu.br'),
        'Banca de Bijuterias',
        'Acessórios variados.',
        '',
        'REJEITADA',
        'Descrição insuficiente dos produtos comercializados.'
    )
ON CONFLICT (barraca_id) DO NOTHING;

-- ---------------------------------
-- PRODUTOS
-- ---------------------------------

INSERT INTO feira_uesb.produto (
    produto_id, barraca_id, categoria_id, nome, descricao, preco, foto_url, estoque, ativo
)
VALUES
    -- Sabores do Sertão
    (
        '50000000-0000-4000-8000-000000000001',
        '40000000-0000-4000-8000-000000000001',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Alimentos' LIMIT 1),
        'Beiju de Tapioca com Coco',
        'Beiju quentinho feito na chapa com coco fresco ralado e manteiga de garrafa.',
        8.50, '', 25, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000002',
        '40000000-0000-4000-8000-000000000001',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Doces e Bolos' LIMIT 1),
        'Bolo de Aipim Caseiro',
        'Fatia generosa de bolo cremoso de aipim com coco.',
        15.00, '', 14, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000003',
        '40000000-0000-4000-8000-000000000001',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Alimentos' LIMIT 1),
        'Queijo Coalho Artesanal (500g)',
        'Queijo coalho produzido por pequenos produtores da região sudoeste.',
        24.00, '', 10, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000004',
        '40000000-0000-4000-8000-000000000001',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Alimentos' LIMIT 1),
        'Cuscuz Recheado com Carne de Sol',
        'Produto temporariamente oculto do catálogo público para demonstração de gestão.',
        16.00, '', 8, FALSE
    ),

    -- Cantinho do Café & Caldo
    (
        '50000000-0000-4000-8000-000000000005',
        '40000000-0000-4000-8000-000000000002',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Bebidas' LIMIT 1),
        'Café Coado da Chapada (200ml)',
        'Café especial de torra média passado na hora.',
        6.00, '', 30, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000006',
        '40000000-0000-4000-8000-000000000002',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Bebidas' LIMIT 1),
        'Caldo de Cana com Limão (500ml)',
        'Moído na hora, servido bem gelado com limão galego.',
        7.50, '', 20, TRUE
    ),

    -- Horta Agroecológica Conquista
    (
        '50000000-0000-4000-8000-000000000007',
        '40000000-0000-4000-8000-000000000003',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Hortifrúti Orgânico' LIMIT 1),
        'Cesta de Hortaliças Orgânicas',
        'Alface crespa, couve, cheiro-verde, tomate-cereja e cenoura colhidos no dia.',
        22.00, '', 12, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000008',
        '40000000-0000-4000-8000-000000000003',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Alimentos' LIMIT 1),
        'Mel Silvestre Puro (500g)',
        'Mel de florada silvestre da caatinga, sem aditivos.',
        28.00, '', 9, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000009',
        '40000000-0000-4000-8000-000000000003',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Hortifrúti Orgânico' LIMIT 1),
        'Ovos Caipiras (Dúzia)',
        'Ovos frescos de galinhas criadas soltas.',
        14.00, '', 18, TRUE
    ),

    -- Ateliê Barro & Fibra
    (
        '50000000-0000-4000-8000-000000000010',
        '40000000-0000-4000-8000-000000000004',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Artesanato' LIMIT 1),
        'Ecobag Bordada UESB',
        'Sacola em algodão cru com bordado manual de flora regional.',
        35.00, '', 7, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000011',
        '40000000-0000-4000-8000-000000000004',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Artesanato' LIMIT 1),
        'Caneca de Cerâmica Artesanal',
        'Modelada à mão em argila local e esmaltada em forno de alta temperatura.',
        32.00, '', 6, TRUE
    ),
    (
        '50000000-0000-4000-8000-000000000012',
        '40000000-0000-4000-8000-000000000004',
        (SELECT categoria_id FROM feira_uesb.categoria WHERE nome = 'Artesanato' LIMIT 1),
        'Pulseira de Macramê',
        'Feita com fio encerado e sementes naturais.',
        18.00, '', 15, TRUE
    )
ON CONFLICT (produto_id) DO NOTHING;

-- ---------------------------------
-- RESERVAS (cobrindo todos os status)
-- ---------------------------------

INSERT INTO feira_uesb.reserva (
    reserva_id, produto_id, nome_consumidor, email_consumidor,
    quantidade, valor, status, criada_em, expira_em, codigo_retirada, retirada_em, id_transacao_pix
)
VALUES
    (
        '60000000-0000-4000-8000-000000000001',
        '50000000-0000-4000-8000-000000000001',
        'Rafael Souza',
        'rafael.souza@uesb.edu.br',
        2, 17.00, 'PENDENTE',
        CURRENT_TIMESTAMP - INTERVAL '10 minutes',
        CURRENT_TIMESTAMP + INTERVAL '2 hours',
        'UESB-1001', NULL, NULL
    ),
    (
        '60000000-0000-4000-8000-000000000002',
        '50000000-0000-4000-8000-000000000002',
        'Camila Ferreira',
        'camila.ferreira@uesb.edu.br',
        1, 15.00, 'PAGA',
        CURRENT_TIMESTAMP - INTERVAL '40 minutes',
        CURRENT_TIMESTAMP + INTERVAL '20 minutes',
        'UESB-1002', NULL, 'PIX-DEMO-2026-0001'
    ),
    (
        '60000000-0000-4000-8000-000000000003',
        '50000000-0000-4000-8000-000000000007',
        'Diego Almeida',
        'diego.almeida@uesb.edu.br',
        1, 22.00, 'RETIRADA',
        CURRENT_TIMESTAMP - INTERVAL '3 hours',
        CURRENT_TIMESTAMP - INTERVAL '2 hours',
        'UESB-1003', CURRENT_TIMESTAMP - INTERVAL '1 hour', 'PIX-DEMO-2026-0002'
    ),
    (
        '60000000-0000-4000-8000-000000000004',
        '50000000-0000-4000-8000-000000000008',
        'Juliana Lima',
        'juliana.lima@uesb.edu.br',
        1, 28.00, 'CANCELADA',
        CURRENT_TIMESTAMP - INTERVAL '5 hours',
        CURRENT_TIMESTAMP - INTERVAL '4 hours',
        'UESB-1004', NULL, NULL
    ),
    (
        '60000000-0000-4000-8000-000000000005',
        '50000000-0000-4000-8000-000000000010',
        'Pedro Henrique',
        'pedro.henrique@uesb.edu.br',
        1, 35.00, 'EXPIRADA',
        CURRENT_TIMESTAMP - INTERVAL '6 hours',
        CURRENT_TIMESTAMP - INTERVAL '5 hours',
        'UESB-1005', NULL, NULL
    ),
    (
        '60000000-0000-4000-8000-000000000006',
        '50000000-0000-4000-8000-000000000012',
        'Fernanda Rocha',
        'fernanda.rocha@uesb.edu.br',
        1, 18.00, 'PENDENTE',
        CURRENT_TIMESTAMP - INTERVAL '3 hours',
        CURRENT_TIMESTAMP - INTERVAL '1 hour',
        'UESB-1006', NULL, NULL
    )
ON CONFLICT (reserva_id) DO NOTHING;

-- ---------------------------------
-- LOGS DE AUDITORIA INICIAIS
-- ---------------------------------

INSERT INTO feira_uesb.log_auditoria (
    log_auditoria_id, entidade, entidade_id, acao, autor, dados_anteriores, dados_novos, criado_em
)
VALUES
    (
        '70000000-0000-4000-8000-000000000001',
        'barraca',
        '40000000-0000-4000-8000-000000000001',
        'AVALIAR',
        '10000000-0000-4000-8000-000000000001',
        '{"status":"PENDENTE"}'::jsonb,
        '{"status":"APROVADA"}'::jsonb,
        CURRENT_TIMESTAMP - INTERVAL '2 days'
    ),
    (
        '70000000-0000-4000-8000-000000000002',
        'barraca',
        '40000000-0000-4000-8000-000000000007',
        'AVALIAR',
        '10000000-0000-4000-8000-000000000001',
        '{"status":"PENDENTE"}'::jsonb,
        '{"status":"REJEITADA","motivoRejeicao":"Descrição insuficiente dos produtos comercializados."}'::jsonb,
        CURRENT_TIMESTAMP - INTERVAL '1 day'
    ),
    (
        '70000000-0000-4000-8000-000000000003',
        'reserva',
        '60000000-0000-4000-8000-000000000002',
        'CONFIRMAR_PAGAMENTO',
        'SISTEMA',
        '{"status":"PENDENTE"}'::jsonb,
        '{"status":"PAGA","idTransacaoPix":"PIX-DEMO-2026-0001"}'::jsonb,
        CURRENT_TIMESTAMP - INTERVAL '35 minutes'
    ),
    (
        '70000000-0000-4000-8000-000000000004',
        'reserva',
        '60000000-0000-4000-8000-000000000003',
        'RETIRAR',
        '20000000-0000-4000-8000-000000000002',
        '{"status":"PAGA"}'::jsonb,
        '{"status":"RETIRADA"}'::jsonb,
        CURRENT_TIMESTAMP - INTERVAL '1 hour'
    )
ON CONFLICT (log_auditoria_id) DO NOTHING;

COMMIT;
