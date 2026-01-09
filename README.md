server.js va servir de serveur API avec les routes CRUD
package.json va lister les dépendances de l'API
moto.json va contenir notre liste de motos
Dockerfile va contenir les instructions pour créer l'image Docker de l'API

index.html sera la structure de la page
style.css sera la mise en forme de la page
script.js sera le code JS qui appelle l'API (http://localhost:3000)

docker-compose.yml sera le chef d'orchestre de nos 3 services

docker-compose up -d --build
cat backend/schema.cql | docker-compose exec -T cassandra-db cqlsh -u admin -p admin
docker-compose exec backend-api npm run import-data   
--> Aller dans le http://localhost

IL faut faire docker-compose ps pour vérifier si les containers backend, frontend, et cassandra sont bien lancés
Ensuite docker-compose backend-api npm run import-data pour importer les motos dans cassandra

Le fichier schema.cql sert à définir la structure de la base de données cassandra. Il contient les instrucitons Cassandra Query Language pour créer la keyspace(qui est l'équivalent d'une base de données, ici moto_db) et de créer la table motos avec ses colonnes et types de données. En gros il permet d'initialiser la base Cassandra avec la structure attendue par l'application avant d'y insérer les données

Parfois le backend ne se run pas. Il faut donc le restart avec la commande : docker-compose restart backend-api
Ensuite vérifier s'il s'est bien redémarré avec : docker-compose ps
Si le backend apparaît enfin, alors exécuter cette commande pour importer les données : docker-compose exec backend-api npm run import-data
Pour voir les logs du backend afin de trouver l'erreur, on fait : docker-compose logs backend-api

Si le backend ne marche toujours pas, alors on va vérfier si cassandra est bien démarée : docker-compose ps cassandra-db
Ensuite, on va créer le schéma avec la commande : cat backend/schema.cql | docker-compose exec -T cassandra-db cqlsh -u admin -p admin
Ensuite vérifier que le keyspace a bien été créé  :docker-compose exec cassandra-db cqlsh -u admin -p admin -e "DESC KEYSPACES;"
Redémarrer le backend : docker-compose restart backend-api
Vérfier que le backend a bien démarré : docker-compose ps
NE PAS OUBLIER D'IMPORTER LES MOTOS AVEC : docker-compose exec backend-api npm run import-data

L'ajout du service cassandra-init a pu régler le problème du backend en utilisant la même image que Cassandra, en montant le fichier schema.cql dans le conteneur, exécute le script schema.cql automatiquement, et s'assure d'être exécuté après que Cassandra soit healthy

L'ajout du service backend-import a pu régler le problème d'importation des données au lancement. Il va utiliser le dockerfile du backend, attendre que backend-api soit bien démarré, exécute la commande npm run import-data

------------------------------------------------------------------------------------------
Base de données orientées graph : Neo4j
--> interface web : http://localhost:7474
-user : neo4j
-password : neo4jpassword

Le port 7687 permet de connecter en bolt le fichier server.js à neo4j
Quand server.js se connecte à bolt://neo4j-db:7687, il utilise le driver neo4j pour ouvrir une connexion Bolt sur le port 7687 et recevoir des données

------------------------------------------------------------------------------------------

COMMANDES DE LANCEMENT:
Si déjà créé et on veut supprimer : docker-compose down -v

LANCER :
docker-compose up -d --build
