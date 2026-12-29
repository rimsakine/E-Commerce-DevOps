# E-Commerce en local avec Docker Compose

Depuis PowerShell, ouvrir la racine du dépôt. Il faut Git, Java 17, Maven, Node.js avec npm compatible avec Angular et Docker Desktop en mode Linux.

## Premier lancement

```powershell
.\Start-Stack.ps1
```

1. Le script génère les identifiants dans `.env` s’il est absent. Ne jamais publier ce fichier. Le conserver avec les volumes, car PostgreSQL et RabbitMQ enregistrent leurs comptes au premier démarrage.
2. Maven produit les JAR manquants après les tests. npm installe les dépendances verrouillées puis compile Angular si la sortie manque. Les Dockerfiles copient les résultats de compilation. Après une modification des sources, utiliser `.\Start-Stack.ps1 -Rebuild`.
3. Compose initialise cinq bases PostgreSQL et RabbitMQ. Config lit les paramètres de `docker/config`. Discovery démarre ensuite et les services peuvent s’enregistrer dans Eureka. Notification conserve ses données H2 dans un volume. L’envoi de courriels est désactivé.
4. Ouvrir http://127.0.0.1:4200 . Nginx sert Angular et transmet les appels sous `/api/` à Gateway. La passerelle utilise les noms DNS de Compose. Seul Nginx publie un port sur la machine. En cas de conflit, ajouter `WEB_PORT=4201` dans `.env` et relancer le script.
5. Le script exécute les contrôles de démarrage. Ils ne simulent ni paiement réel ni commande complète.

## Contrôles et arrêt

```powershell
docker compose ps -a
.\Test-Stack.ps1
docker compose logs --tail 50 gateway
docker compose down
```

L’arrêt conserve les volumes. Pour redémarrer avec les images existantes, utiliser `docker compose up -d --wait --wait-timeout 900`. Les changements dans `docker/init.sql` ne s’appliquent pas automatiquement aux bases existantes. Cette configuration est destinée à la démonstration locale.
