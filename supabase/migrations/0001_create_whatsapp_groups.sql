-- Migration 0001: Tabela de grupos WhatsApp sincronizados
-- Projeto: Resumo de Grupos (AULA 23)
-- Data: 2026-03-23

CREATE TABLE IF NOT EXISTS whatsapp_groups (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  jid TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  participant_count INTEGER DEFAULT 0,
  last_sync TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_whatsapp_groups_jid ON whatsapp_groups (jid);

-- Trigger para atualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_whatsapp_groups_updated_at
  BEFORE UPDATE ON whatsapp_groups
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- RLS
ALTER TABLE whatsapp_groups ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read on whatsapp_groups"
  ON whatsapp_groups FOR SELECT TO anon USING (true);

CREATE POLICY "Allow service role all on whatsapp_groups"
  ON whatsapp_groups FOR ALL TO service_role USING (true) WITH CHECK (true);
