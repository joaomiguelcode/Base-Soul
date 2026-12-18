ALTER TABLE painel_orgs ADD UNIQUE INDEX IF NOT EXISTS idx_painel_orgs_org (org);
