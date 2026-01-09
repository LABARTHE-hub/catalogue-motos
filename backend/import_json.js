const fs = require('fs');
const path = require('path');
const cassandra = require('cassandra-driver');
const { v4: uuidv4 } = require('uuid');

const authProvider = new cassandra.auth.PlainTextAuthProvider(
  process.env.CASSANDRA_USER || 'admin',
  process.env.CASSANDRA_PASSWORD || 'admin'
);

const client = new cassandra.Client({
  contactPoints: [process.env.CASSANDRA_HOST || 'cassandra-db'],
  localDataCenter: 'datacenter1',
  keyspace: 'moto_db',
  authProvider: authProvider
});

async function importData() {
  try {
    await client.connect();
    console.log('✅ Connecté à Cassandra');

    const filePath = path.join(__dirname, 'moto.json');
    const allMotos = JSON.parse(fs.readFileSync(filePath, 'utf8'));

    // Dé-duplication
    const uniqueMotos = new Map();
    allMotos.forEach(moto => {
      const key = `${(moto.marque||'').trim()}-${(moto.nom||'').trim()}-${moto.annee||0}`;
      if (!uniqueMotos.has(key)) uniqueMotos.set(key, moto);
    });
    const motosToImport = Array.from(uniqueMotos.values());

    const queries = [];

    motosToImport.forEach(moto => {
        const id = uuidv4();
        const bucket = 1; 
        
        const nomLower = moto.nom ? moto.nom.toLowerCase() : null;
        const marqueLower = moto.marque ? moto.marque.toLowerCase() : null;
        const elementsMecaniquesStr = moto.elements_mecaniques 
            ? (typeof moto.elements_mecaniques === 'object' ? JSON.stringify(moto.elements_mecaniques) : String(moto.elements_mecaniques)) 
            : null;
        
        // --- Nettoyage des Maps (évite l'erreur "Map null") ---
        let prixMapSanitized = null;
        if (moto.prix) {
             prixMapSanitized = {};
             for (const k in moto.prix) {
                 const val = parseInt(moto.prix[k]);
                 if (!isNaN(val)) prixMapSanitized[k] = val;
             }
             if (Object.keys(prixMapSanitized).length === 0) prixMapSanitized = null;
        }

        let puissanceMapSanitized = null;
        if (moto.puissance) {
             puissanceMapSanitized = {};
             for (const k in moto.puissance) {
                 const val = parseFloat(moto.puissance[k]);
                 if (!isNaN(val)) puissanceMapSanitized[k] = val;
             }
             if (Object.keys(puissanceMapSanitized).length === 0) puissanceMapSanitized = null;
        }

        // --- Extraction des prix pour le tri ---
        let prixNeuf = null;
        if (moto.prix && moto.prix.neuf) {
             const p = parseInt(moto.prix.neuf);
             if (!isNaN(p)) prixNeuf = p;
        }

        let prixOccasion = null;
        if (moto.prix && moto.prix.occasion) {
             const p = parseInt(moto.prix.occasion);
             if (!isNaN(p)) prixOccasion = p;
        }

        let prixTri = null;
        if (prixNeuf !== null) {
            prixTri = prixNeuf;
        } else if (prixOccasion !== null) {
            prixTri = prixOccasion;
        }

        // Autres champs
        const annee = moto.annee || 0; 
        const vitesseMax = (moto.vitesse_max && !isNaN(parseInt(moto.vitesse_max))) ? parseInt(moto.vitesse_max) : null;
        const temps0a100 = (moto.temps_0_100 && !isNaN(parseFloat(moto.temps_0_100))) ? parseFloat(moto.temps_0_100) : null;
        const conso = (moto.conso_carburant && !isNaN(parseFloat(moto.conso_carburant))) ? parseFloat(moto.conso_carburant) : null;
        const reservoir = (moto.capacite_reservoir && !isNaN(parseFloat(moto.capacite_reservoir))) ? parseFloat(moto.capacite_reservoir) : null;

        const commonParams = [
            id, bucket,
            moto.nom || null, nomLower,
            moto.marque || null, marqueLower,
            moto.type || null,
            moto.cylindree || null,
            moto.poids || null,
            prixMapSanitized,      
            prixNeuf, prixOccasion, prixTri,
            puissanceMapSanitized, 
            moto.annee || null,
            moto.temps_0_100 || null,
            moto.vitesse_max || null,
            moto.hauteur_selle || null,
            moto.longueur || null,
            elementsMecaniquesStr,
            moto.bridable_a2 || false,
            moto.conso_carburant || null,
            moto.capacite_reservoir || null,
            moto.type_carburant || null,
            moto.nombre_rapports || null
        ];

        const insertQueryBase = `(
            id, bucket, nom, nom_search, marque, marque_search, categorie, cylindree, poids, 
            prix, prix_neuf, prix_occasion, prix_tri, 
            puissance, annee, temps_0_100, vitesse_max, hauteur_selle, longueur, 
            elements_mecaniques, bridable_a2, conso_carburant, capacite_reservoir, type_carburant, nombre_rapports
        ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`;

        queries.push({ query: `INSERT INTO motos ${insertQueryBase}`, params: commonParams });
        // --- Import des motos pour le tri coirssant
        if (prixTri !== null) queries.push({ query: `INSERT INTO motos_by_prix ${insertQueryBase}`, params: commonParams });
        queries.push({ query: `INSERT INTO motos_by_annee ${insertQueryBase}`, params: commonParams });
        if (vitesseMax !== null) queries.push({ query: `INSERT INTO motos_by_vitesse ${insertQueryBase}`, params: commonParams });
        if (temps0a100 !== null) queries.push({ query: `INSERT INTO motos_by_temps ${insertQueryBase}`, params: commonParams });
        if (conso !== null) queries.push({ query: `INSERT INTO motos_by_conso ${insertQueryBase}`, params: commonParams });
        if (reservoir !== null) queries.push({ query: `INSERT INTO motos_by_reservoir ${insertQueryBase}`, params: commonParams });

        // --- Import des motos pour le tri décroissants
        if (prixTri !== null) queries.push({ query: `INSERT INTO motos_by_prix_desc ${insertQueryBase}`, params: commonParams });
        queries.push({ query: `INSERT INTO motos_by_annee_desc ${insertQueryBase}`, params: commonParams });
        if (vitesseMax !== null) queries.push({ query: `INSERT INTO motos_by_vitesse_desc ${insertQueryBase}`, params: commonParams });
        if (temps0a100 !== null) queries.push({ query: `INSERT INTO motos_by_temps_desc ${insertQueryBase}`, params: commonParams });
        if (conso !== null) queries.push({ query: `INSERT INTO motos_by_conso_desc ${insertQueryBase}`, params: commonParams });
        if (reservoir !== null) queries.push({ query: `INSERT INTO motos_by_reservoir_desc ${insertQueryBase}`, params: commonParams });
    });

    console.log(`Préparation de ${queries.length} requêtes d'insertion...`);
    
    // --- Taille des lots réduite à 5 (évite l'erreur "Batch too large") ---
    const chunkSize = 5; 
    
    for (let i = 0; i < queries.length; i += chunkSize) {
        const chunk = queries.slice(i, i + chunkSize);
        try {
            await client.batch(chunk, { prepare: true });
        } catch (err) {
            console.error(`⚠️ Erreur sur un lot: ${err.message}`);
        }
        if (i % 500 === 0) console.log(`... ${i} / ${queries.length} traitées`);
    }

    console.log('✅ Importation terminée !');

  } catch (error) {
    console.error('❌ ERREUR FATALE :', error);
    process.exit(1);
  } finally {
    await client.shutdown();
  }
}

importData();