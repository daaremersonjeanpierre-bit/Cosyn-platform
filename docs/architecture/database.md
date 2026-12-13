Architecture de la base de données COSYN

1. Objectif

COSYN utilise une base de données centrale afin de connecter les différents modules de son écosystème au sein d'une infrastructure commune.

La base de données doit garantir la cohérence, la sécurité, l'intégrité et l'évolutivité des informations.

2. Architecture générale

- Système de gestion : PostgreSQL.
- Architecture : base centrale et modulaire.
- Backend : Supabase.
- Authentification : Supabase Auth.
- Sécurité : Row Level Security (RLS).
- Messagerie électronique : fournisseur externe.

Chaque module possède ses propres données et responsabilités, tout en communiquant avec les autres modules selon des règles contrôlées.

3. Gestion du Compte COSYN

Le Compte COSYN constitue le système central d'identité de l'écosystème.

Un utilisateur possède un compte central lui permettant d'accéder aux différents modules autorisés.

Le Compte COSYN est indépendant des adresses e-mail COSYN.

3.1. Table "accounts"

La table "accounts" représente le compte technique de l'utilisateur dans COSYN.

Colonnes prévues :

Colonne| Type| Description
"id"| UUID| Clé primaire et référence à "auth.users.id"
"status"| TEXT| État du compte
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification
"closed_at"| TIMESTAMPTZ| Date de fermeture éventuelle

États autorisés :

- "pending" : configuration initiale en attente.
- "active" : compte fonctionnel.
- "suspended" : compte temporairement suspendu.
- "closed" : compte fermé.

Règles :

- L'identifiant est directement celui de Supabase Auth.
- Un compte Auth correspond à une seule ligne dans "accounts".
- Un trigger PostgreSQL crée automatiquement la ligne après l'insertion dans "auth.users".
- La fermeture demandée par l'utilisateur doit aboutir à une suppression définitive, après une procédure contrôlée.

La suppression doit tenir compte des relations, des données des autres utilisateurs, des obligations légales de conservation et des éventuelles données détenues par des fournisseurs externes.

Le passage à l'état "closed" et la suppression définitive doivent être organisés dans un processus cohérent.

4. Profils utilisateurs

4.1. Table "profiles"

La table "profiles" contient les informations personnelles et publiques associées à un compte.

Colonnes prévues :

Colonne| Type| Description
"account_id"| UUID| Clé primaire et référence à "accounts.id"
"first_name"| TEXT| Prénom obligatoire
"last_name"| TEXT| Nom obligatoire
"display_name"| TEXT| Nom public obligatoire
"avatar_url"| TEXT| Adresse de l'image de profil
"bio"| TEXT| Biographie facultative
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification

Règles :

- Un compte possède un seul profil.
- Le prénom et le nom sont obligatoires.
- Le nom public est obligatoire.
- Le nom public peut être différent du prénom et du nom.
- Le nom public n'est pas nécessairement unique.
- L'avatar et la biographie sont facultatifs.
- Les informations privées ne doivent pas être exposées automatiquement.

Le prénom et le nom pourront également servir à générer une proposition d'adresse COSYN lorsque l'utilisateur souhaite en créer une.

Les adresses électroniques ne sont pas stockées dans cette table.

5. Préférences personnelles

5.1. Table "account_preferences"

Cette table conserve les préférences générales de chaque compte.

Colonnes prévues :

Colonne| Type| Description
"account_id"| UUID| Clé primaire et référence au compte
"language"| TEXT| Langue de l'interface
"timezone"| TEXT| Fuseau horaire
"theme"| TEXT| Thème d'affichage
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification

Valeurs par défaut confirmées :

- Langue : "ht" (créole haïtien).
- Thème : "light" (clair).
- Fuseau horaire de secours : "America/Port-au-Prince".

Thèmes disponibles :

- "light" : clair.
- "dark" : sombre.
- "system" : adaptation aux paramètres de l'appareil.

Le fuseau horaire doit être détecté automatiquement lorsque cela est possible. L'utilisateur doit pouvoir le modifier.

Le fuseau horaire haïtien sert de valeur de secours lorsque la détection automatique échoue.

6. Préférences de notifications

6.1. Table "notification_preferences"

Cette table permet à chaque utilisateur de personnaliser les notifications provenant des différents modules COSYN.

Structure envisagée :

Colonne| Type| Description
"id"| UUID| Identifiant de la préférence
"account_id"| UUID| Compte concerné
"module_key"| TEXT| Identifiant du module
"category_key"| TEXT| Identifiant de la catégorie
"enabled"| BOOLEAN| Préférence activée ou désactivée
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification

Une contrainte d'unicité doit empêcher plusieurs préférences pour le même compte, le même module et la même catégorie.

Principes confirmés :

- Les catégories sont organisées par module.
- Chaque module définit ses propres catégories.
- Chaque module définit les valeurs par défaut de ses catégories.
- L'utilisateur peut personnaliser ses préférences.
- Un nouveau module peut ajouter des catégories sans modification structurelle de la table centrale.

La gestion des valeurs par défaut et des éventuelles préférences personnalisées reste à préciser lors de l'implémentation.

7. Rôles et permissions

COSYN adopte un modèle hybride à trois niveaux de portée :

- Global : le rôle s'applique à l'ensemble de COSYN.
- Module : le rôle s'applique à un module précis.
- Ressource : le rôle s'applique à une ressource précise d'un module, par exemple une boutique dans COSYN Market.

7.1. Tables prévues

- "roles" : catalogue des rôles disponibles.
- "permissions" : catalogue des autorisations.
- "role_permissions" : association entre les rôles et les permissions.
- "account_roles" : attribution des rôles aux comptes et définition de leur portée.
- Une table dédiée au journal d'audit sera également prévue.

7.2. Cumul des rôles

Un même Compte COSYN peut posséder plusieurs rôles simultanément, dans différents modules et différentes ressources.

Les permissions des rôles actifs sont cumulatives, chacune dans son périmètre. Les restrictions de sécurité explicites doivent primer sur les autorisations ordinaires.

7.3. Attribution et délégation

Les acteurs autorisés à attribuer des rôles sont :

- Les administrateurs globaux, dans l'ensemble de COSYN.
- Les administrateurs de modules, dans leur module.
- Les propriétaires ou responsables autorisés de ressources, pour leurs ressources.

Garde-fous :

- Aucun acteur ne peut attribuer un rôle hors de son périmètre.
- Aucun acteur ne peut déléguer une autorité supérieure à celle qu'il est autorisé à transmettre.
- Un administrateur de module ne peut pas attribuer de rôle global ni intervenir dans un autre module.
- Un propriétaire de ressource ne peut gérer que les rôles de sa ressource.
- Les droits d'attribution et de révocation doivent être contrôlés côté serveur.

7.4. Durée des rôles

Les attributions peuvent être permanentes ou temporaires.

- Une attribution permanente reste active jusqu'à sa révocation.
- Une attribution temporaire possède une date d'expiration.
- Un rôle temporaire cesse d'accorder des permissions à son expiration.
- Une attribution peut être révoquée avant son expiration.

7.5. Suspension d'un compte

Lorsqu'un compte est suspendu :

- Toutes ses permissions sont immédiatement bloquées.
- Ses attributions de rôles sont conservées.
- À la réactivation, seuls les rôles encore valides redeviennent actifs.
- Les rôles expirés pendant la suspension ne sont pas réactivés.

7.6. Révocation et réattribution

Lorsqu'un rôle est retiré :

- Son attribution reste conservée dans l'historique avec le statut "revoked".
- La date de révocation et l'identité de l'acteur responsable sont enregistrées.
- Un motif peut être ajouté.

Si le même rôle est attribué à nouveau, une nouvelle attribution est créée. L'ancienne attribution n'est jamais réactivée.

7.7. Journal d'audit

Les événements sensibles liés aux rôles et aux permissions doivent être enregistrés.

Le journal doit notamment conserver :

- Le type d'opération.
- Le compte concerné.
- Le rôle concerné, si applicable.
- Le périmètre concerné.
- L'acteur responsable.
- La date et l'heure.
- Le motif éventuel.

La consultation est limitée au périmètre de responsabilité :

- Administrateurs globaux : historique global.
- Administrateurs de modules : historique de leur module.
- Propriétaires ou responsables autorisés : historique de leurs ressources.

Les consultations du journal devraient elles-mêmes être enregistrées.

7.8. Immutabilité et conservation

Le journal d'audit est immuable, y compris pour les administrateurs globaux.

- Aucun utilisateur ne peut modifier ou supprimer directement un événement.
- Une correction doit créer un nouvel événement lié à l'événement initial.
- L'auteur et la date de la correction sont conservés.
- Les protections doivent être appliquées au niveau de la base de données et des accès serveur.

La conservation est indéfinie, avec archivage adapté, sous réserve des obligations légales et des exigences de protection des données personnelles.

7.9. Points restant à concevoir

Avant les migrations SQL, il faudra préciser :

- Les colonnes et contraintes exactes des tables.
- Le catalogue initial des rôles et permissions.
- Le modèle de propriété des ressources.
- Les règles détaillées de délégation.
- La structure du journal d'audit.
- Les politiques RLS et les fonctions serveur d'autorisation.
- Les mécanismes d'archivage et de sauvegarde.

8. Adresses et messagerie COSYN

8.1. Principes

Un Compte COSYN peut exister sans adresse COSYN.

La création d'une adresse est facultative et peut être effectuée ultérieurement.

Chaque compte peut posséder plusieurs adresses, à condition qu'elles soient uniques dans l'ensemble de l'écosystème.

8.2. Processus de création

1. COSYN propose un identifiant à partir du prénom et du nom.
2. Le système vérifie sa disponibilité.
3. L'utilisateur peut accepter la proposition.
4. Il peut choisir un autre identifiant disponible.
5. Il peut annuler ou reporter la création.
6. L'adresse est attribuée uniquement après confirmation et réservation réussie.

Format prioritaire :

"prenomnom@cosyn.com"

En cas d'indisponibilité, un identifiant avec numéro peut être proposé.

8.3. Types d'adresses

Le système doit distinguer :

- Adresse principale.
- Adresse secondaire.
- Alias associé à une boîte existante.
- Adresse indépendante disposant de sa propre boîte.

8.4. Tables prévues

- "user_emails" : adresses associées aux comptes.
- "mailboxes" : références des boîtes indépendantes.
- "email_aliases" : associations entre alias et boîtes.
- "email_provider_accounts" : références nécessaires à l'intégration du fournisseur externe.

Le contenu des messages et les opérations de messagerie seront gérés selon l'architecture du fournisseur retenu.

9. Organisation modulaire

Les données seront organisées par domaines fonctionnels :

- Identité et comptes.
- Profils et préférences.
- Rôles et permissions.
- COSYN Mail.
- COSYN Market.
- COSYN Encyclopedia.
- COSYN Maps.
- COSYN Search.
- COSYN Contributor.
- COSYN Portal.

Chaque module reste responsable de ses données, même si les informations sont conservées dans une base centrale.

10. Sécurité et intégrité

La conception doit prévoir :

- Identifiants uniques.
- Contraintes d'intégrité référentielle.
- Contraintes d'unicité.
- Politiques RLS.
- Séparation des permissions.
- Validation des données côté serveur.
- Protection contre les modifications non autorisées.
- Gestion sécurisée des suppressions.
- Protection des informations personnelles.

Les opérations sensibles ne doivent pas dépendre uniquement du frontend.

11. Évolution de l'architecture

La base de données doit permettre l'ajout progressif de nouveaux modules sans compromettre la cohérence de l'écosystème.

Toute nouvelle table doit respecter les principes communs d'identification, d'intégrité, de sécurité et de séparation des responsabilités.

12. État de conception

Les décisions principales des tables "accounts", "profiles" et "account_preferences" sont confirmées.

La conception fonctionnelle de "notification_preferences" est confirmée, mais ses mécanismes précis de valeurs par défaut restent à définir.

Le modèle hybride des rôles est confirmé, mais ses tables détaillées restent à concevoir.

Aucune migration SQL fonctionnelle n'est encore validée.

Les prochaines étapes sont :

1. Finaliser les rôles et permissions.
2. Finaliser les relations et contraintes de toutes les tables.
3. Vérifier la cohérence du schéma global.
4. Préparer les migrations Supabase.
5. Tester les migrations avant leur adoption.

---

Statut : conception technique en cours.

Projet : COSYN Platform.