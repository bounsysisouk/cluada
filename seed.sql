/* 5 VISITEURS */
INSERT INTO visiteur (nom, prenom, societe) VALUES
  ('Leroy',   'Sophie', 'Cabinet Axium'),
  ('Bernard', 'Marc',   'TechParts SARL'),
  ('Petit',   'Julie',  'RH Partners'),
  ('Moreau',  'Paul',   'LogiPro'),
  ('Garnier', 'Emma',   'DataCo');

/* 10 VISITES */
INSERT INTO visite (visiteur_id, employe_id, date_visite, motif) VALUES
    (1, 3, '2026-06-02 10:00', 'reunion'),
    (1, 7, '2026-06-10 14:00', 'reunion'),
    (2, 12, '2026-06-03 08:30', 'livraison'),
    (2, 12, '2026-06-09 10:15', 'livraison'),
    (3, 1 , '2026-06-04 11:00', 'entretient'),
    (3, 23, '2026-06-11 15:00', 'entretient'),
    (4, 28, '2026-06-05 09:00', 'livraison'),
    (4, 30, '2026-06-12 10:00', 'livraison'),
    (5, 19, '2026-06-16 11:00', 'reunion'),
    (5, 21, '2026-06-22 12:00', 'reunion')