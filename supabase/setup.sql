-- Run this once in the Supabase SQL Editor before running the ingestion workflow.

-- 1. Enable pgvector
create extension if not exists vector;

-- 2. Table that stores document chunks and their embeddings
--    768 = output size of Gemini "text-embedding-004" (n8n's default).
--    If you pick a different embedding model, change 768 everywhere below.
create table if not exists rag (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector(768)
);

-- 3. Similarity search function used by the n8n Supabase Vector Store node
create or replace function match_rag (
  query_embedding vector(768),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (rag.embedding <=> query_embedding) as similarity
  from rag
  where metadata @> filter
  order by rag.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- Optional: clear old data before re-ingesting the PDF
-- truncate table rag;
