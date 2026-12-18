ALTER TABLE police_actions ADD INDEX IF NOT EXISTS idx_pa_status (status);
ALTER TABLE police_actions ADD INDEX IF NOT EXISTS idx_pa_created_by (created_by);
ALTER TABLE police_actions ADD INDEX IF NOT EXISTS idx_pa_created_at (created_at);
ALTER TABLE police_action_members ADD INDEX IF NOT EXISTS idx_pam_action_id (action_id);
ALTER TABLE police_action_members ADD INDEX IF NOT EXISTS idx_pam_user_id (user_id);
ALTER TABLE police_action_members ADD INDEX IF NOT EXISTS idx_pam_action_status (action_id, status);
