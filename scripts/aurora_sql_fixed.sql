CREATE EXTENSION IF NOT EXISTS vector;

CREATE SCHEMA IF NOT EXISTS bedrock_integration;

DO apply 
BEGIN 
    CREATE ROLE bedrock_user LOGIN; 
EXCEPTION WHEN duplicate_object THEN 
    RAISE NOTICE 'Role already exists'; 
END apply;

GRANT ALL ON SCHEMA bedrock_integration to bedrock_user;

CREATE TABLE IF NOT EXISTS bedrock_integration.bedrock_kb (
    id uuid PRIMARY KEY,
    embedding vector(1024),  -- 1024 dimensions for Cohere
    chunks text,
    metadata json
);

-- Vector index for semantic search
CREATE INDEX IF NOT EXISTS bedrock_kb_embedding_idx ON bedrock_integration.bedrock_kb USING hnsw (embedding vector_cosine_ops);

-- Full-text search index for chunks column (REQUIRED by Bedrock)
CREATE INDEX IF NOT EXISTS bedrock_kb_chunks_idx ON bedrock_integration.bedrock_kb USING gin (to_tsvector('simple', chunks));
