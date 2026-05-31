#!/bin/bash
# Run with: sudo -u postgres bash /home/rodrigo/Downloads/Syntopicon-master/setup_db_full.sh
set -e

echo "=== Criando base de dados ==="
psql -c "DROP DATABASE IF EXISTS syntopicon_dev;"
psql -c "DROP USER IF EXISTS syntopicon;"
psql -c "CREATE USER syntopicon WITH PASSWORD 'syntopicon_dev';"
psql -c "CREATE DATABASE syntopicon_dev OWNER syntopicon;"
psql -c "GRANT ALL PRIVILEGES ON DATABASE syntopicon_dev TO syntopicon;"
psql -d syntopicon_dev -c "CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\";"

echo "=== Criando schema (via SQLAlchemy) — usar o API Python ==="
echo "DONE: database ready. Run 'python3 syntopicon.py' to create tables."
echo ""
echo "=== Carregando dados de CSV ==="

DB="syntopicon_dev"
CSV="/home/rodrigo/Downloads/Syntopicon-master/server/db/src/data/csv"

# Criar tabelas manualmente (schema simplificado compatível com Python API)
psql -d $DB -U postgres <<'SQL'
CREATE TABLE IF NOT EXISTS author (
    id         SERIAL PRIMARY KEY,
    last_name  TEXT NOT NULL,
    first_name TEXT
);

CREATE TABLE IF NOT EXISTS referrer (
    id         SERIAL PRIMARY KEY,
    user_id    INT,
    last_name  TEXT NOT NULL,
    first_name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS work (
    id         SERIAL PRIMARY KEY,
    volume_id  INT,
    author_id  INT NOT NULL REFERENCES author(id),
    author     TEXT NOT NULL,
    title      TEXT NOT NULL,
    translator TEXT
);

CREATE TABLE IF NOT EXISTS topic (
    id          SERIAL PRIMARY KEY,
    referrer_id INT NOT NULL REFERENCES referrer(id),
    name        TEXT NOT NULL,
    subtopics   JSON
);

CREATE TABLE IF NOT EXISTS subtopic (
    id          SERIAL PRIMARY KEY,
    topic_id    INT NOT NULL REFERENCES topic(id),
    alt_id      TEXT,
    referrer_id INT NOT NULL REFERENCES referrer(id),
    description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS summary (
    id      SERIAL PRIMARY KEY,
    summary TEXT NOT NULL,
    alt_id  TEXT
);

CREATE TABLE IF NOT EXISTS excerpt (
    id           SERIAL PRIMARY KEY,
    alt_id       TEXT,
    text         TEXT NOT NULL,
    reference_id INT
);

CREATE TABLE IF NOT EXISTS reference (
    id          SERIAL PRIMARY KEY,
    topic_id    INT NOT NULL REFERENCES topic(id),
    subtopic_id INT NOT NULL REFERENCES subtopic(id),
    author_id   INT NOT NULL REFERENCES author(id),
    work_id     INT NOT NULL REFERENCES work(id),
    summary_id  INT NOT NULL REFERENCES summary(id),
    excerpt_id  INT NOT NULL REFERENCES excerpt(id),
    referrer_id INT NOT NULL REFERENCES referrer(id),
    author      TEXT NOT NULL,
    volume      INT,
    page_start  TEXT,
    page_end    TEXT,
    notes       TEXT,
    upvotes     INT NOT NULL DEFAULT 0,
    downvotes   INT NOT NULL DEFAULT 0
);
SQL

echo "=== Importando CSVs ==="
psql -d $DB -U postgres -c "\COPY referrer (id,user_id,last_name,first_name) FROM '$CSV/referrer.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY author (id,last_name,first_name) FROM '$CSV/author.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY work (id,volume_id,author_id,author,title,translator) FROM '$CSV/work.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY topic (id,referrer_id,name,subtopics) FROM '$CSV/topic.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY subtopic (id,topic_id,alt_id,referrer_id,description) FROM '$CSV/subtopic.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY summary (id,summary,alt_id) FROM '$CSV/summary.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY excerpt (id,alt_id,text,reference_id) FROM '$CSV/excerpt.csv' CSV HEADER;"
psql -d $DB -U postgres -c "\COPY reference (id,topic_id,subtopic_id,author_id,work_id,author,volume,page_start,page_end,notes,summary_id,excerpt_id,referrer_id,upvotes,downvotes) FROM '$CSV/reference.csv' CSV HEADER;"

# Actualizar sequências
psql -d $DB -U postgres -c "SELECT setval('author_id_seq', (SELECT MAX(id) FROM author)+1);"
psql -d $DB -U postgres -c "SELECT setval('referrer_id_seq', (SELECT MAX(id) FROM referrer)+1);"
psql -d $DB -U postgres -c "SELECT setval('work_id_seq', (SELECT MAX(id) FROM work)+1);"
psql -d $DB -U postgres -c "SELECT setval('topic_id_seq', (SELECT MAX(id) FROM topic)+1);"
psql -d $DB -U postgres -c "SELECT setval('subtopic_id_seq', (SELECT MAX(id) FROM subtopic)+1);"
psql -d $DB -U postgres -c "SELECT setval('summary_id_seq', (SELECT MAX(id) FROM summary)+1);"
psql -d $DB -U postgres -c "SELECT setval('excerpt_id_seq', (SELECT MAX(id) FROM excerpt)+1);"
psql -d $DB -U postgres -c "SELECT setval('reference_id_seq', (SELECT MAX(id) FROM reference)+1);"

echo ""
echo "=== Verificação ==="
psql -d $DB -U postgres -c "SELECT 'autores' as tabela, count(*) FROM author UNION ALL SELECT 'obras', count(*) FROM work UNION ALL SELECT 'tópicos', count(*) FROM topic UNION ALL SELECT 'subtópicos', count(*) FROM subtopic UNION ALL SELECT 'referências', count(*) FROM reference;"

echo ""
echo "✓ Base de dados syntopicon_dev pronta!"
