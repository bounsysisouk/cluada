/* CREATION DU TYPE ENUM POUR LE MOTIF */
CREATE TYPE motif_visite AS ENUM
('reunion', 'entretient', 'livraison', 'autre');

/* CREATION DE LA TABLE VISITEUR */
CREATE TABLE visiteur (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    societe VARCHAR(100) NOT NULL
);

/* CREATION DE LA TABLE VISTE (fait le lien) */
CREATE TABLE visite (
    id SERIAL PRIMARY KEY,
    visiteur_id INTEGER NOT NULL
    REFERENCES visiteur(id) ON DELETE CASCADE,
    employe_id INTEGER NOT NULL
    REFERENCES employe(id) ON DELETE CASCADE,
    date_visite TIMESTAMP NOT NULL,
    motif motif_visite NOT NULL DEFAULT 'autre'
);
