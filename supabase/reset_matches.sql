-- ⚠️ ATTENTION : CE SCRIPT EFFACE TOUS LES MATCHS ET PRONOSTICS ⚠️

-- 1. Vider les tables
TRUNCATE TABLE matches CASCADE;

-- 2. Assurer la colonne group_name si elle n'existe pas (au cas où schema.sql n'est pas relancé)
DO $$ 
BEGIN 
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='matches' AND column_name='group_name') THEN
        ALTER TABLE matches ADD COLUMN group_name TEXT;
    END IF;
END $$;

-- 3. Assurer la contrainte d'unicité
ALTER TABLE matches DROP CONSTRAINT IF EXISTS unique_match_schedule;
ALTER TABLE matches ADD CONSTRAINT unique_match_schedule UNIQUE (team_a, team_b, start_at);

-- 4. Insérer les 72 matchs des phases de groupes
INSERT INTO matches (team_a, team_b, start_at, status, phase, group_name, flag_a_url, flag_b_url) VALUES
-- Groupe A
('Mexique', 'Afrique du Sud', '2026-06-11 21:00:00+01', 'pending', 'poules', 'Groupe A', 'https://flagcdn.com/w40/mx.png', 'https://flagcdn.com/w40/za.png'),
('Corée du Sud', 'UEFA Playoff D', '2026-06-12 04:00:00+01', 'pending', 'poules', 'Groupe A', 'https://flagcdn.com/w40/kr.png', NULL),
('Afrique du Sud', 'UEFA Playoff D', '2026-06-18 16:00:00+01', 'pending', 'poules', 'Groupe A', 'https://flagcdn.com/w40/za.png', NULL),
('Mexique', 'Corée du Sud', '2026-06-19 01:00:00+01', 'pending', 'poules', 'Groupe A', 'https://flagcdn.com/w40/mx.png', 'https://flagcdn.com/w40/kr.png'),
('Corée du Sud', 'Afrique du Sud', '2026-06-25 01:00:00+01', 'pending', 'poules', 'Groupe A', 'https://flagcdn.com/w40/kr.png', 'https://flagcdn.com/w40/za.png'),
('UEFA Playoff D', 'Mexique', '2026-06-25 01:00:00+01', 'pending', 'poules', 'Groupe A', NULL, 'https://flagcdn.com/w40/mx.png'),

-- Groupe B
('Canada', 'UEFA Playoff A', '2026-06-12 21:00:00+01', 'pending', 'poules', 'Groupe B', 'https://flagcdn.com/w40/ca.png', NULL),
('Suisse', 'Qatar', '2026-06-13 21:00:00+01', 'pending', 'poules', 'Groupe B', 'https://flagcdn.com/w40/ch.png', 'https://flagcdn.com/w40/qa.png'),
('Canada', 'Qatar', '2026-06-18 21:00:00+01', 'pending', 'poules', 'Groupe B', 'https://flagcdn.com/w40/ca.png', 'https://flagcdn.com/w40/qa.png'),
('UEFA Playoff A', 'Suisse', '2026-06-19 04:00:00+01', 'pending', 'poules', 'Groupe B', NULL, 'https://flagcdn.com/w40/ch.png'),
('Qatar', 'UEFA Playoff A', '2026-06-24 19:00:00+01', 'pending', 'poules', 'Groupe B', 'https://flagcdn.com/w40/qa.png', NULL),
('Suisse', 'Canada', '2026-06-24 19:00:00+01', 'pending', 'poules', 'Groupe B', 'https://flagcdn.com/w40/ch.png', 'https://flagcdn.com/w40/ca.png'),

-- Groupe C
('Brésil', 'Maroc', '2026-06-13 00:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/br.png', 'https://flagcdn.com/w40/ma.png'),
('Écosse', 'Haïti', '2026-06-13 03:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/gb-sct.png', 'https://flagcdn.com/w40/ht.png'),
('Maroc', 'Haïti', '2026-06-19 00:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/ma.png', 'https://flagcdn.com/w40/ht.png'),
('Brésil', 'Écosse', '2026-06-20 03:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/br.png', 'https://flagcdn.com/w40/gb-sct.png'),
('Haïti', 'Brésil', '2026-06-24 16:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/ht.png', 'https://flagcdn.com/w40/br.png'),
('Maroc', 'Écosse', '2026-06-24 16:00:00+01', 'pending', 'poules', 'Groupe C', 'https://flagcdn.com/w40/ma.png', 'https://flagcdn.com/w40/gb-sct.png'),

-- Groupe D
('USA', 'Paraguay', '2026-06-13 21:00:00+01', 'pending', 'poules', 'Groupe D', 'https://flagcdn.com/w40/us.png', 'https://flagcdn.com/w40/py.png'),
('Australie', 'UEFA Playoff D2', '2026-06-13 21:00:00+01', 'pending', 'poules', 'Groupe D', 'https://flagcdn.com/w40/au.png', NULL),
('USA', 'Australie', '2026-06-19 21:00:00+01', 'pending', 'poules', 'Groupe D', 'https://flagcdn.com/w40/us.png', 'https://flagcdn.com/w40/au.png'),
('Paraguay', 'UEFA Playoff D2', '2026-06-20 04:00:00+01', 'pending', 'poules', 'Groupe D', 'https://flagcdn.com/w40/py.png', NULL),
('UEFA Playoff D2', 'USA', '2026-06-25 21:00:00+01', 'pending', 'poules', 'Groupe D', NULL, 'https://flagcdn.com/w40/us.png'),
('Australie', 'Paraguay', '2026-06-25 21:00:00+01', 'pending', 'poules', 'Groupe D', 'https://flagcdn.com/w40/au.png', 'https://flagcdn.com/w40/py.png'),

-- Groupe E
('Allemagne', 'Curaçao', '2026-06-14 21:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/de.png', 'https://flagcdn.com/w40/cw.png'),
('Équateur', 'Côte d''Ivoire', '2026-06-15 01:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/ec.png', 'https://flagcdn.com/w40/ci.png'),
('Allemagne', 'Équateur', '2026-06-20 21:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/de.png', 'https://flagcdn.com/w40/ec.png'),
('Curaçao', 'Côte d''Ivoire', '2026-06-21 04:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/cw.png', 'https://flagcdn.com/w40/ci.png'),
('Côte d''Ivoire', 'Allemagne', '2026-06-26 19:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/ci.png', 'https://flagcdn.com/w40/de.png'),
('Curaçao', 'Équateur', '2026-06-26 19:00:00+01', 'pending', 'poules', 'Groupe E', 'https://flagcdn.com/w40/cw.png', 'https://flagcdn.com/w40/ec.png'),

-- Groupe F
('Pays-Bas', 'Japon', '2026-06-14 21:00:00+01', 'pending', 'poules', 'Groupe F', 'https://flagcdn.com/w40/nl.png', 'https://flagcdn.com/w40/jp.png'),
('Tunisie', 'UEFA Playoff B', '2026-06-15 04:00:00+01', 'pending', 'poules', 'Groupe F', 'https://flagcdn.com/w40/tn.png', NULL),
('Pays-Bas', 'Tunisie', '2026-06-20 21:00:00+01', 'pending', 'poules', 'Groupe F', 'https://flagcdn.com/w40/nl.png', 'https://flagcdn.com/w40/tn.png'),
('Japon', 'UEFA Playoff B', '2026-06-21 01:00:00+01', 'pending', 'poules', 'Groupe F', 'https://flagcdn.com/w40/jp.png', NULL),
('UEFA Playoff B', 'Pays-Bas', '2026-06-26 21:00:00+01', 'pending', 'poules', 'Groupe F', NULL, 'https://flagcdn.com/w40/nl.png'),
('Japon', 'Tunisie', '2026-06-26 21:00:00+01', 'pending', 'poules', 'Groupe F', 'https://flagcdn.com/w40/jp.png', 'https://flagcdn.com/w40/tn.png'),

-- Groupe G
('Belgique', 'Iran', '2026-06-15 21:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/be.png', 'https://flagcdn.com/w40/ir.png'),
('Égypte', 'Nouvelle-Zélande', '2026-06-16 01:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/eg.png', 'https://flagcdn.com/w40/nz.png'),
('Belgique', 'Égypte', '2026-06-21 21:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/be.png', 'https://flagcdn.com/w40/eg.png'),
('Iran', 'Nouvelle-Zélande', '2026-06-22 04:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/ir.png', 'https://flagcdn.com/w40/nz.png'),
('Nouvelle-Zélande', 'Belgique', '2026-06-27 19:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/nz.png', 'https://flagcdn.com/w40/be.png'),
('Iran', 'Égypte', '2026-06-27 19:00:00+01', 'pending', 'poules', 'Groupe G', 'https://flagcdn.com/w40/ir.png', 'https://flagcdn.com/w40/eg.png'),

-- Groupe H
('Espagne', 'Uruguay', '2026-06-15 21:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/es.png', 'https://flagcdn.com/w40/uy.png'),
('Arabie Saoudite', 'Cabo Verde', '2026-06-16 04:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/sa.png', 'https://flagcdn.com/w40/cv.png'),
('Espagne', 'Arabie Saoudite', '2026-06-21 21:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/es.png', 'https://flagcdn.com/w40/sa.png'),
('Uruguay', 'Cabo Verde', '2026-06-22 01:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/uy.png', 'https://flagcdn.com/w40/cv.png'),
('Cabo Verde', 'Espagne', '2026-06-27 21:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/cv.png', 'https://flagcdn.com/w40/es.png'),
('Uruguay', 'Arabie Saoudite', '2026-06-27 21:00:00+01', 'pending', 'poules', 'Groupe H', 'https://flagcdn.com/w40/uy.png', 'https://flagcdn.com/w40/sa.png'),

-- Groupe I
('France', 'Sénégal', '2026-06-16 21:00:00+01', 'pending', 'poules', 'Groupe I', 'https://flagcdn.com/w40/fr.png', 'https://flagcdn.com/w40/sn.png'),
('Norvège', 'Barrages Inter 1', '2026-06-17 01:00:00+01', 'pending', 'poules', 'Groupe I', 'https://flagcdn.com/w40/no.png', NULL),
('France', 'Norvège', '2026-06-22 21:00:00+01', 'pending', 'poules', 'Groupe I', 'https://flagcdn.com/w40/fr.png', 'https://flagcdn.com/w40/no.png'),
('Sénégal', 'Barrages Inter 1', '2026-06-23 04:00:00+01', 'pending', 'poules', 'Groupe I', 'https://flagcdn.com/w40/sn.png', NULL),
('Barrages Inter 1', 'France', '2026-06-28 19:00:00+01', 'pending', 'poules', 'Groupe I', NULL, 'https://flagcdn.com/w40/fr.png'),
('Sénégal', 'Norvège', '2026-06-28 19:00:00+01', 'pending', 'poules', 'Groupe I', 'https://flagcdn.com/w40/sn.png', 'https://flagcdn.com/w40/no.png'),

-- Groupe J
('Argentine', 'Algérie', '2026-06-16 21:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/ar.png', 'https://flagcdn.com/w40/dz.png'),
('Jordanie', 'Autriche', '2026-06-17 04:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/jo.png', 'https://flagcdn.com/w40/at.png'),
('Argentine', 'Jordanie', '2026-06-22 21:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/ar.png', 'https://flagcdn.com/w40/jo.png'),
('Algérie', 'Autriche', '2026-06-23 01:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/dz.png', 'https://flagcdn.com/w40/at.png'),
('Autriche', 'Argentine', '2026-06-28 21:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/at.png', 'https://flagcdn.com/w40/ar.png'),
('Algérie', 'Jordanie', '2026-06-28 21:00:00+01', 'pending', 'poules', 'Groupe J', 'https://flagcdn.com/w40/dz.png', 'https://flagcdn.com/w40/jo.png'),

-- Groupe K
('Portugal', 'Ouzbékistan', '2026-06-17 21:00:00+01', 'pending', 'poules', 'Groupe K', 'https://flagcdn.com/w40/pt.png', 'https://flagcdn.com/w40/uz.png'),
('Barrages Inter 2', 'Colombie', '2026-06-18 01:00:00+01', 'pending', 'poules', 'Groupe K', NULL, 'https://flagcdn.com/w40/co.png'),
('Portugal', 'Barrages Inter 2', '2026-06-23 21:00:00+01', 'pending', 'poules', 'Groupe K', 'https://flagcdn.com/w40/pt.png', NULL),
('Ouzbékistan', 'Colombie', '2026-06-24 04:00:00+01', 'pending', 'poules', 'Groupe K', 'https://flagcdn.com/w40/uz.png', 'https://flagcdn.com/w40/co.png'),
('Colombie', 'Portugal', '2026-06-29 19:00:00+01', 'pending', 'poules', 'Groupe K', 'https://flagcdn.com/w40/co.png', 'https://flagcdn.com/w40/pt.png'),
('Ouzbékistan', 'Barrages Inter 2', '2026-06-29 19:00:00+01', 'pending', 'poules', 'Groupe K', 'https://flagcdn.com/w40/uz.png', NULL),

-- Groupe L
('Angleterre', 'Croatie', '2026-06-17 21:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/gb-eng.png', 'https://flagcdn.com/w40/hr.png'),
('Ghana', 'Panama', '2026-06-18 04:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/gh.png', 'https://flagcdn.com/w40/pa.png'),
('Angleterre', 'Ghana', '2026-06-23 21:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/gb-eng.png', 'https://flagcdn.com/w40/gh.png'),
('Croatie', 'Panama', '2026-06-24 01:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/hr.png', 'https://flagcdn.com/w40/pa.png'),
('Panama', 'Angleterre', '2026-06-29 21:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/pa.png', 'https://flagcdn.com/w40/gb-eng.png'),
('Croatie', 'Ghana', '2026-06-29 21:00:00+01', 'pending', 'poules', 'Groupe L', 'https://flagcdn.com/w40/hr.png', 'https://flagcdn.com/w40/gh.png');
