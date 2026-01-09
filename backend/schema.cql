CREATE KEYSPACE IF NOT EXISTS moto_db WITH REPLICATION = { 'class' : 'SimpleStrategy', 'replication_factor' : 1 };

USE moto_db;

/* Table Principale (Tri par défaut / ID) */
CREATE TABLE IF NOT EXISTS motos (
    id UUID PRIMARY KEY,
    prix_tri INT,
    bucket INT,
    nom TEXT, 
    nom_search TEXT,
    marque TEXT,
    marque_search TEXT,
    categorie TEXT,
    cylindree INT, 
    poids INT,
    prix MAP<TEXT, INT>, 
    prix_neuf INT, 
    prix_occasion INT,
    puissance MAP<TEXT, FLOAT>,
    annee INT,
    temps_0_100 FLOAT,
    vitesse_max INT,
    hauteur_selle INT, 
    longueur INT,
    elements_mecaniques TEXT,
    bridable_a2 BOOLEAN,
    conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, 
    nombre_rapports INT
);

/* Table triée par PRIX */
CREATE TABLE IF NOT EXISTS motos_by_prix (
    bucket INT, prix_tri INT, prix_neuf INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_occasion INT,puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), prix_tri, id)
) WITH CLUSTERING ORDER BY (prix_tri ASC, id ASC);

/* Table triée par ANNÉE */
CREATE TABLE IF NOT EXISTS motos_by_annee (
    bucket INT, prix_tri INT, annee INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), annee, id)
) WITH CLUSTERING ORDER BY (annee ASC, id ASC);

/* Table triée par VITESSE MAX */
CREATE TABLE IF NOT EXISTS motos_by_vitesse (
    bucket INT, prix_tri INT, vitesse_max INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), vitesse_max, id)
) WITH CLUSTERING ORDER BY (vitesse_max ASC, id ASC);

/* Table triée par 0 à 100 km/h */
CREATE TABLE IF NOT EXISTS motos_by_temps (
    bucket INT, prix_tri INT, temps_0_100 FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), temps_0_100, id)
) WITH CLUSTERING ORDER BY (temps_0_100 ASC, id ASC);

/* Table triée par CONSOMMATION */
CREATE TABLE IF NOT EXISTS motos_by_conso (
    bucket INT, prix_tri INT, conso_carburant FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), conso_carburant, id)
) WITH CLUSTERING ORDER BY (conso_carburant ASC, id ASC);

/* Table triée par RÉSERVOIR */
CREATE TABLE IF NOT EXISTS motos_by_reservoir (
    bucket INT, prix_tri INT, capacite_reservoir FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), capacite_reservoir, id)
) WITH CLUSTERING ORDER BY (capacite_reservoir ASC, id ASC);


/* --- INDEX --- */
/* Il faut recréer les index sur CHAQUE table pour permettre le filtrage + tri */

/* Index pour motos_by_prix */
CREATE INDEX IF NOT EXISTS ON motos_by_prix (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_prix (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_prix (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_prix (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_prix (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_prix (elements_mecaniques);

/* Index pour motos_by_annee */
CREATE INDEX IF NOT EXISTS ON motos_by_annee (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_annee (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_annee (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_annee (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_annee (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_annee (elements_mecaniques);

/* Index pour motos_by_vitesse */
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse (annee);

/* Index pour motos_by_temps */
CREATE INDEX IF NOT EXISTS ON motos_by_temps (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_temps (annee);

/* Index pour motos_by_conso */
CREATE INDEX IF NOT EXISTS ON motos_by_conso (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_conso (annee);

/* Index pour motos_by_reservoir */
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir (annee);

/* Index sur la table principale (au cas où pas de tri) */
CREATE INDEX IF NOT EXISTS ON motos (marque_search);
CREATE INDEX IF NOT EXISTS ON motos (nom_search);
CREATE INDEX IF NOT EXISTS ON motos (categorie);
CREATE INDEX IF NOT EXISTS ON motos (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos (bridable_a2);

/* --- TABLES DE TRI DÉCROISSANT (DESC) --- */

/* Prix Décroissant */
CREATE TABLE IF NOT EXISTS motos_by_prix_desc (
    bucket INT, prix_tri INT, prix_neuf INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), prix_tri, id)
) WITH CLUSTERING ORDER BY (prix_tri DESC, id ASC); /* <--- C'est ici que la magie opère */

/* Année Décroissante */
CREATE TABLE IF NOT EXISTS motos_by_annee_desc (
    bucket INT, prix_tri INT, annee INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), annee, id)
) WITH CLUSTERING ORDER BY (annee DESC, id ASC);

/* Vitesse Décroissante */
CREATE TABLE IF NOT EXISTS motos_by_vitesse_desc (
    bucket INT, prix_tri INT, vitesse_max INT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), vitesse_max, id)
) WITH CLUSTERING ORDER BY (vitesse_max DESC, id ASC);

/* 0-100 Décroissant */
CREATE TABLE IF NOT EXISTS motos_by_temps_desc (
    bucket INT, prix_tri INT, temps_0_100 FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), temps_0_100, id)
) WITH CLUSTERING ORDER BY (temps_0_100 DESC, id ASC);

/* Conso Décroissante */
CREATE TABLE IF NOT EXISTS motos_by_conso_desc (
    bucket INT, prix_tri INT, conso_carburant FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, capacite_reservoir FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), conso_carburant, id)
) WITH CLUSTERING ORDER BY (conso_carburant DESC, id ASC);

/* Réservoir Décroissant */
CREATE TABLE IF NOT EXISTS motos_by_reservoir_desc (
    bucket INT, prix_tri INT, capacite_reservoir FLOAT, id UUID,
    nom TEXT, nom_search TEXT, marque TEXT, marque_search TEXT, categorie TEXT,
    cylindree INT, poids INT, prix MAP<TEXT, INT>, prix_neuf INT, prix_occasion INT, puissance MAP<TEXT, FLOAT>, annee INT,
    temps_0_100 FLOAT, vitesse_max INT, hauteur_selle INT, longueur INT,
    elements_mecaniques TEXT, bridable_a2 BOOLEAN, conso_carburant FLOAT,
    type_carburant TEXT, nombre_rapports INT,
    PRIMARY KEY ((bucket), capacite_reservoir, id)
) WITH CLUSTERING ORDER BY (capacite_reservoir DESC, id ASC);


/* --- INDEX SECONDAIRES POUR LES TABLES DESC --- */
/* Indispensable pour pouvoir filtrer (Marque, A2...) sur ces nouvelles tables */

/* Index pour motos_by_prix_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_prix_desc (elements_mecaniques);

/* Index pour motos_by_annee_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_annee_desc (elements_mecaniques);

/* Index pour motos_by_vitesse_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_vitesse_desc (annee);

/* Index pour motos_by_temps_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_temps_desc (annee);

/* Index pour motos_by_conso_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_conso_desc (annee);

/* Index pour motos_by_reservoir_desc */
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (marque_search);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (nom_search);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (categorie);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (bridable_a2);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (type_carburant);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (elements_mecaniques);
CREATE INDEX IF NOT EXISTS ON motos_by_reservoir_desc (annee);