-- Migration 0002: Tabela de resumos diarios por grupo
-- Projeto: Resumo de Grupos (AULA 23)
-- Data: 2026-03-23

CREATE TABLE IF NOT EXISTS group_summaries (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  group_id UUID NOT NULL REFERENCES whatsapp_groups(id) ON DELETE CASCADE,
  summary_text TEXT NOT NULL,
  messages_count INTEGER DEFAULT 0,
  summary_date DATE NOT NULL,
  period_start TIMESTAMP WITH TIME ZONE,
  period_end TIMESTAMP WITH TIME ZONE,
  model_used TEXT DEFAULT 'gpt-4o-mini',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL
);

-- Evita resumos duplicados no mesmo dia/grupo
CREATE UNIQUE INDEX IF NOT EXISTS idx_group_summaries_unique_daily
  ON group_summaries (group_id, summary_date);

CREATE INDEX IF NOT EXISTS idx_group_summaries_date
  ON group_summaries (summary_date DESC);

CREATE INDEX IF NOT EXISTS idx_group_summaries_group_id
  ON group_summaries (group_id);

-- RLS
ALTER TABLE group_summaries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read on group_summaries"
  ON group_summaries FOR SELECT TO anon USING (true);

CREATE POLICY "Allow service role all on group_summaries"
  ON group_summaries FOR ALL TO service_role USING (true) WITH CHECK (true);
