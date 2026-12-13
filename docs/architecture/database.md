Architecture de la base de données COSYN

1. Objectif

COSYN utilise une base de données centrale afin de connecter les différents modules de son écosystème au sein d'une infrastructure commune.

La base de données doit garantir la cohérence, la sécurité, l'intégrité et la disponibilité des informations.

2. Architecture générale

- Système de gestion : PostgreSQL.
- Architecture : base de données centrale et modulaire.
- Backend : Supabase.
- Authentification : service centralisé.
- Sécurité : politiques d'accès et Row Level Security (RLS).

Chaque module possède ses propres données et responsabilités, tout en pouvant communiquer avec les autres modules selon des règles contrôlées.

3. Gestion du Compte COSYN

Le Compte COSYN constitue le système central d'identité de l'écosystème.

Un utilisateur crée un seul compte central pour accéder aux différents services COSYN.

Le compte doit être indépendant des adresses e-mail COSYN.

3.1 Données principales

Les informations du compte et du profil seront organisées séparément.

Tables envisagées :

- "users" : informations principales du compte.
- "profiles" : informations du profil utilisateur.
- "user_settings" : préférences personnelles.
- "user_roles" : rôles attribués aux utilisateurs.
- "roles" : définition des rôles.
- "permissions" : autorisations disponibles.
- "role_permissions" : relations entre rôles et permissions.

L'identifiant technique du compte doit être unique et stable.

4. Gestion des adresses e-mail COSYN

Chaque Compte COSYN peut posséder plusieurs adresses e-mail COSYN.

Une adresse e-mail n'est pas obligatoire pour créer ou conserver un Compte COSYN.

4.1 Création d'une adresse

Lorsqu'un utilisateur souhaite créer une adresse COSYN :

1. COSYN peut générer une proposition à partir de son prénom et de son nom.
2. Le système vérifie la disponibilité de cette adresse.
3. L'utilisateur peut accepter la proposition ou choisir un autre identifiant.
4. Il peut également annuler la procédure ou reporter sa décision.
5. L'adresse est définitivement attribuée uniquement après confirmation et réservation réussie.

4.2 Format des adresses

Format prioritaire :

"prenomnom@cosyn.com"

Si l'adresse est déjà utilisée, COSYN peut proposer un identifiant avec un numéro :

"prenomnom2@cosyn.com"

Les identifiants doivent être normalisés et uniques dans l'ensemble de l'écosystème.

4.3 Types d'adresses

Le système doit distinguer :

- Adresse principale : adresse de référence parmi les adresses COSYN du compte.
- Adresse secondaire : autre adresse associée au compte.
- Alias : adresse supplémentaire qui redirige vers une boîte existante.
- Boîte indépendante : adresse disposant de son propre espace de messagerie.

Un alias ne doit pas être considéré automatiquement comme une boîte indépendante.

4.4 Tables envisagées

- "user_emails" : adresses associées aux comptes.
- "mailboxes" : références des boîtes de messagerie indépendantes.
- "email_aliases" : relations entre alias et boîtes.
- "email_provider_accounts" : références nécessaires à l'intégration du fournisseur externe.

Les données et le contenu des messages seront gérés selon l'architecture du fournisseur de messagerie retenu.

5. Rôles et permissions

Les rôles et permissions doivent être centralisés afin de permettre une gestion cohérente des accès dans les différents modules.

Les permissions doivent être vérifiées côté serveur et ne jamais dépendre uniquement de l'interface utilisateur.

6. Organisation modulaire des données

Les tables seront organisées par domaine fonctionnel :

- Identité et comptes.
- Profils et préférences.
- Permissions et autorisations.
- COSYN Mail.
- COSYN Market.
- COSYN Encyclopedia.
- COSYN Maps.
- COSYN Search.
- COSYN Contributor.
- COSYN Portal.

Chaque module reste responsable de ses données, même si les informations sont conservées dans une base centrale.

7. Sécurité et intégrité

La conception doit prévoir :

- Des identifiants uniques.
- Des contraintes d'intégrité référentielle.
- Des contraintes d'unicité pour les adresses e-mail.
- Des politiques RLS.
- Une séparation des permissions.
- Une validation des données côté serveur.
- Une protection contre les modifications non autorisées.
Une gestion sécurisée des suppressions et des changements d'adresse.

8. Évolution de l'architecture

Cette architecture constitue la base de référence pour la conception du schéma PostgreSQL de COSYN.

Les tables, colonnes, relations, contraintes et index seront définis progressivement avant leur implémentation dans les migrations Supabase.