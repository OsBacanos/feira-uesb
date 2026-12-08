-- Dados iniciais para testes locais da Feira Comunitária da UESB.
-- Organizador padrão: organizador@uesb.edu.br / Admin@123

BEGIN;

INSERT INTO feira_uesb.organizador (nome, email, senha_hash)
VALUES (
    'Organizador UESB',
    'organizador@uesb.edu.br',
    'pbkdf2-sha256$tvapFvxlKqzqFPUvZu183w==$054V27cfIkEqzJgIzn+w8BSflcbeUVtV4obQpLIkxXg='
)
ON CONFLICT (email) DO NOTHING;

INSERT INTO feira_uesb.categoria (nome, ativa)
SELECT nome, 'ATIVA'::feira_uesb.status_categoria
FROM (VALUES ('Alimentos'), ('Artesanato'), ('Bebidas')) AS c(nome)
WHERE NOT EXISTS (
    SELECT 1 FROM feira_uesb.categoria existing WHERE existing.nome = c.nome
);

INSERT INTO feira_uesb.edicao_feira (data_realizacao)
SELECT (CURRENT_DATE + INTERVAL '7 days')::timestamptz
WHERE NOT EXISTS (
    SELECT 1 FROM feira_uesb.edicao_feira
);

COMMIT;
