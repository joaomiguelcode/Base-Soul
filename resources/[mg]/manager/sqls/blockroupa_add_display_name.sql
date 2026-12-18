-- Adiciona rótulo opcional para a lista no Manager (instalações que já rodaram blockroupa.sql).
ALTER TABLE `manager_blockroupa_rules`
  ADD COLUMN `display_name` varchar(128) DEFAULT NULL COMMENT 'Rótulo opcional (só Manager)' AFTER `drawable`;
