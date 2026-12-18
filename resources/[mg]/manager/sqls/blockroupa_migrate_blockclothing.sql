-- Migração das regras de resources/[Dev]/blockclothing/config.lua → manager_blockroupa_rules
-- Pré-requisito: executar antes blockroupa.sql (CREATE TABLE).
--
-- Mapeamento:
--   mp_f_freemode_01 → gender 'female'
--   mp_m_freemode_01 → gender 'male'
--   sapato            → slot 'sapatos' (nome usado no blockroupa/manager)
--   jaquetas          → slot 'jaqueta'
--
-- Omitido (não existem no blockroupa atual): cabelo, manchas, maquiagem, blush, sardas, pelos.
--   Ex.: female cabelo drawable 379 com ids [3743] — cadastrar manualmente se outro resource usar.

INSERT INTO `manager_blockroupa_rules` (`gender`, `slot`, `drawable`, `permission`, `ids`, `enabled`) VALUES

-- ========== FEMALE (mp_f_freemode_01) ==========
('female', 'mascara', 8, NULL, '[71,149,1375]', 1),
('female', 'mascara', 60, NULL, '[149]', 1),
('female', 'mascara', 83, NULL, '[149]', 1),
('female', 'mascara', 93, NULL, '[170]', 1),
('female', 'mascara', 94, NULL, '[170]', 1),
('female', 'mascara', 249, NULL, '[149]', 1),
('female', 'mascara', 250, NULL, '[1326,562,8013]', 1),
('female', 'mascara', 332, NULL, '[66]', 1),
('female', 'mascara', 381, NULL, '[26]', 1),
('female', 'mascara', 392, NULL, '[229]', 1),
('female', 'mascara', 439, NULL, '[1326,562,8013]', 1),
('female', 'mascara', 440, NULL, '[26]', 1),
('female', 'mascara', 441, NULL, '[26]', 1),
('female', 'mascara', 442, NULL, '[26]', 1),
('female', 'mascara', 445, NULL, '[1326,562,8013]', 1),
('female', 'mascara', 447, NULL, '[672]', 1),
('female', 'mascara', 450, NULL, '[2494,3674]', 1),
('female', 'mascara', 465, NULL, '[521]', 1),
('female', 'mascara', 466, NULL, '[26]', 1),
('female', 'mascara', 467, NULL, '[6238]', 1),
('female', 'mascara', 468, NULL, '[71,149,1375]', 1),
('female', 'mascara', 470, NULL, '[672]', 1),
('female', 'mascara', 475, NULL, '[149]', 1),
('female', 'mascara', 476, NULL, '[149]', 1),
('female', 'mascara', 484, NULL, '[149]', 1),
('female', 'mascara', 485, NULL, '[1020,7260,7308]', 1),
('female', 'mascara', 486, NULL, '[4545]', 1),
('female', 'mascara', 487, NULL, '[4545]', 1),
('female', 'mascara', 489, NULL, '[9853]', 1),
('female', 'mascara', 490, NULL, '[9853]', 1),
('female', 'mascara', 494, NULL, '[14,18,9158]', 1),
('female', 'mascara', 495, NULL, '[6238]', 1),
('female', 'mascara', 496, NULL, '[149]', 1),
('female', 'mascara', 497, NULL, '[1326,562,8013,10004]', 1),
('female', 'mascara', 498, NULL, '[1326,562,8013,10004]', 1),
('female', 'mascara', 499, NULL, '[149]', 1),
('female', 'mascara', 500, NULL, '[1]', 1),
('female', 'mascara', 501, NULL, '[149]', 1),

('female', 'maos', 555, NULL, '[1]', 1),

('female', 'calca', 437, 'NMRY', NULL, 1),
('female', 'calca', 446, NULL, '[1]', 1),

('female', 'mochila', 324, 'NMRY', NULL, 1),
('female', 'mochila', 329, NULL, '[1]', 1),

('female', 'sapatos', 243, 'RoupaCupula', NULL, 1),
('female', 'sapatos', 244, 'RoupaCupula', NULL, 1),
('female', 'sapatos', 311, NULL, '[1]', 1),

('female', 'acessorios', 452, NULL, '[1]', 1),

('female', 'blusa', 478, 'RoupaCupula', NULL, 1),
('female', 'blusa', 518, NULL, '[1]', 1),

('female', 'adesivo', 175, NULL, '[170]', 1),
('female', 'adesivo', 254, NULL, '[170]', 1),
('female', 'adesivo', 250, NULL, '[8341,8537]', 1),
('female', 'adesivo', 251, NULL, '[8341,8537]', 1),
('female', 'adesivo', 253, NULL, '[492,4722,4729,4775]', 1),
('female', 'adesivo', 255, NULL, '[170]', 1),
('female', 'adesivo', 257, NULL, '[15]', 1),
('female', 'adesivo', 258, NULL, '[15]', 1),
('female', 'adesivo', 259, NULL, '[15]', 1),
('female', 'adesivo', 260, NULL, '[26]', 1),
('female', 'adesivo', 262, NULL, '[13190]', 1),

('female', 'jaqueta', 874, 'NMRY', NULL, 1),
('female', 'jaqueta', 890, NULL, '[492,4722,4729,4775]', 1),
('female', 'jaqueta', 894, NULL, '[492,4722,4729,4775]', 1),
('female', 'jaqueta', 906, NULL, '[492,4722,4729,4775]', 1),
('female', 'jaqueta', 915, NULL, '[1]', 1),

('female', 'chapeu', 119, NULL, '[1]', 1),
('female', 'chapeu', 189, NULL, '[26]', 1),

-- ========== MALE (mp_m_freemode_01) ==========
('male', 'mascara', 317, NULL, '[7222]', 1),

('male', 'calca', 343, 'RoupaCupula', NULL, 1),
('male', 'calca', 369, NULL, '[5579]', 1),

('male', 'mochila', 265, NULL, '[57]', 1),
('male', 'mochila', 267, 'NMRY', NULL, 1),

('male', 'sapatos', 195, 'RoupaCupula', NULL, 1),
('male', 'sapatos', 215, NULL, '[5579]', 1),

('male', 'blusa', 296, 'RoupaCupula', NULL, 1),

('male', 'jaqueta', 524, 'RoupaCupula', NULL, 1),
('male', 'jaqueta', 701, 'NMRY', NULL, 1),
('male', 'jaqueta', 703, NULL, '[103,9132]', 1),
('male', 'jaqueta', 723, NULL, '[5579]', 1),

('male', 'chapeu', 120, NULL, '[1]', 1);
