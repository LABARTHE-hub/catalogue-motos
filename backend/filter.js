function buildFilterQuery(requestBody) {
  // 1. DÉTERMINER LA TABLE CIBLE EN FONCTION DU TRI
  const sortParam = requestBody.sort || 'default';
  
  // Mappage : 'param_tri' => { table: 'nom_table', orderBy: 'clause_cql' }
  const sortStrategy = {
      'prix_asc': { table: 'motos_by_prix', order: '' }, // ASC est par défaut dans la table
      'prix_desc': { table: 'motos_by_prix_desc', order: '' },
      
      'annee_asc': { table: 'motos_by_annee', order: '' },
      'annee_desc': { table: 'motos_by_annee_desc', order: '' },
      
      'vitesse_max_asc': { table: 'motos_by_vitesse', order: '' },
      'vitesse_max_desc': { table: 'motos_by_vitesse_desc', order: '' },
      
      'temps_0_100_asc': { table: 'motos_by_temps', order: '' },
      'temps_0_100_desc': { table: 'motos_by_temps_desc', order: '' },
      
      'conso_carburant_asc': { table: 'motos_by_conso', order: '' },
      'conso_carburant_desc': { table: 'motos_by_conso_desc', order: '' },
      
      'capacite_reservoir_asc': { table: 'motos_by_reservoir', order: '' },
      'capacite_reservoir_desc': { table: 'motos_by_reservoir_desc', order: '' },
      
      'default': { table: 'motos_by_annee', order: '' } // Par défaut par année
  };

  const strategy = sortStrategy[sortParam] || sortStrategy['default'];
  const table = strategy.table;

  // 2. CONSTRUIRE LES FILTRES
  const filterMap = {
    'marque': { column: 'marque_search', operator: '=' },
    'nom': { column: 'nom_search', operator: '=' },
    'type': { column: 'categorie', operator: '=' },
    
    // Filtres numériques
    'annee': { column: 'annee', operator: '=' },
    'bridable_a2': { column: 'bridable_a2', operator: '=' },
    'moteur': { column: 'type_carburant', operator: '=' },
    'moteurt_type': { column: 'elements_mecaniques', operator: '=' },
    
    // Pour les plages (min/max), on peut filtrer SI la colonne est indexée
    'annee_min': { column: 'annee', operator: '>=' },
    'annee_max': { column: 'annee', operator: '<=' }
  };

  const queryClauses = [`bucket = 1`]; // OBLIGATOIRE pour trier
  const params = [];

  for (const key in requestBody) {
    if (key === 'sort') continue; // On ignore le champ sort ici

    const filter = filterMap[key];
    if (filter && requestBody[key]) {
      queryClauses.push(`${filter.column} ${filter.operator} ?`);
      
      let value = requestBody[key];
      
      if (key === 'marque') value = value.toLowerCase();
      if (key === 'marque') value = value.trim();
      if (key === 'nom') value = value.toLowerCase().trim();
      if (filter.column === 'annee') value = parseInt(value, 10);
      if (filter.column === 'bridable_a2') value = (value === 'true' || value === '1');
      
      params.push(value);
    }
  }

  // 3. ASSEMBLER LA REQUÊTE
  // Note: On ajoute ALLOW FILTERING car on filtre sur des index secondaires
  const query = `SELECT * FROM ${table} WHERE ${queryClauses.join(' AND ')} ${strategy.order} ALLOW FILTERING`;
  
  return { query, params };
}

module.exports = { buildFilterQuery };