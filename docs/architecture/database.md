Architecture de la base de données COSYN

1. Objectif

COSYN utilise une base de données centrale afin de connecter les différents modules de son écosystème au sein d'une infrastructure commune.

La base doit garantir la cohérence, la sécurité, l'intégrité et l'évolutivité des informations.

2. Architecture générale

- Système de gestion : PostgreSQL.
- Architecture : base centrale et modulaire.
- Backend : Supabase.
- Authentification : Supabase Auth.
- Sécurité : Row Level Security (RLS).
- Messagerie électronique : fournisseur externe.

Chaque module conserve ses propres données et responsabilités, tout en communiquant avec les autres modules selon des règles contrôlées.

3. Gestion du Compte COSYN

Le Compte COSYN constitue le système central d'identité de l'écosystème. Un utilisateur possède un compte central lui permettant d'accéder aux différents modules autorisés.

Le Compte COSYN est indépendant des adresses e-mail COSYN.

3.1. Table "accounts"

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
- La suppression doit tenir compte des relations, des données des autres utilisateurs, des obligations légales de conservation et des fournisseurs externes.

4. Profils utilisateurs

4.1. Table "profiles"

Un compte possède un seul profil.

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

- Le prénom, le nom et le nom public sont obligatoires.
- Le nom public peut être différent du prénom et du nom.
- Le nom public n'est pas nécessairement unique.
- L'avatar et la biographie sont facultatifs.
- Les informations privées ne doivent pas être exposées automatiquement.
- Le prénom et le nom pourront servir à proposer une adresse COSYN.
- Les adresses électroniques ne sont pas stockées dans cette table.

5. Préférences personnelles

5.1. Table "account_preferences"

Colonne| Type| Description
"account_id"| UUID| Clé primaire et référence au compte
"language"| TEXT| Langue de l'interface
"timezone"| TEXT| Fuseau horaire
"theme"| TEXT| Thème d'affichage
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification

Valeurs par défaut :

- Langue : "ht" (créole haïtien).
- Thème : "light" (clair).
- Fuseau horaire de secours : "America/Port-au-Prince".

Thèmes disponibles : "light", "dark", "system".

Le fuseau horaire doit être détecté automatiquement lorsque cela est possible. L'utilisateur peut le modifier.

6. Préférences de notifications

6.1. Table "notification_preferences"

Colonne| Type| Description
"id"| UUID| Identifiant de la préférence
"account_id"| UUID| Compte concerné
"module_key"| TEXT| Identifiant du module
"category_key"| TEXT| Identifiant de la catégorie
"enabled"| BOOLEAN| Préférence activée ou désactivée
"created_at"| TIMESTAMPTZ| Date de création
"updated_at"| TIMESTAMPTZ| Dernière modification

Une contrainte d'unicité doit empêcher plusieurs préférences pour le même compte, le même module et la même catégorie.

Principes :

- Les catégories sont organisées par module.
- Chaque module définit ses propres catégories et valeurs par défaut.
- L'utilisateur peut personnaliser ses préférences.
- Un nouveau module peut ajouter des catégories sans modification structurelle de la table centrale.
- Lorsqu'aucune préférence personnalisée n'existe, la valeur par défaut définie par le module s'applique.

Le mécanisme technique de gestion des valeurs par défaut reste à préciser.

7. Rôles et permissions

COSYN adopte un modèle hybride à trois portées :

- Globale : le rôle s'applique à l'ensemble de COSYN.
- Module : le rôle s'applique à un module précis.
- Ressource : le rôle s'applique à une ressource précise d'un module, par exemple une boutique dans COSYN Market.

7.1. Tables prévues

- "roles" : catalogue des rôles disponibles.
- "permissions" : catalogue des permissions.
- "role_permissions" : association entre les rôles et les permissions.
- "account_roles" : attribution des rôles aux comptes et définition de leur portée.
- Une table dédiée au journal d'audit.

7.2. Cumul des rôles et permissions

- Un même Compte COSYN peut posséder plusieurs rôles simultanément.
- Ces rôles peuvent concerner différentes portées, différents modules et différentes ressources.
- Les permissions des rôles actifs sont cumulatives dans leurs périmètres respectifs.
- Les restrictions de sécurité explicites priment sur les autorisations ordinaires.
- Une permission ne doit jamais être accordée en dehors de son périmètre.

7.3. Attribution et délégation

Les acteurs autorisés à attribuer des rôles sont :

- Les administrateurs globaux, dans l'ensemble de COSYN.
- Les administrateurs de modules, dans leur module.
- Les propriétaires ou responsables autorisés de ressources, pour leurs ressources.

Garde-fous :

- Aucun acteur ne peut attribuer un rôle hors de son périmètre.
- Aucun acteur ne peut déléguer une autorité supérieure à celle qu'il est autorisé à transmettre.
- Un administrateur de module ne peut pas attribuer de rôle global ni intervenir dans un autre module.
- Un responsable de ressource ne peut gérer que les rôles de sa ressource.
- Les droits d'attribution et de révocation doivent être vérifiés côté serveur.
- La possession d'un rôle ne suffit pas, à elle seule, à prouver le droit de déléguer ce rôle.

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
- À la réactivation, seuls les rôles encore valides peuvent redevenir actifs.
- Les rôles expirés pendant la suspension ne sont pas réactivés.

La suspension du compte ne modifie pas l'état intrinsèque de chaque attribution : elle bloque l'utilisation de ses permissions.

7.6. Révocation et réattribution

Lorsqu'un rôle est retiré :

- L'ancienne attribution est conservée dans l'historique.
- La date de révocation et l'identité de l'acteur responsable sont enregistrées.
- Un motif de révocation peut être ajouté.
- Une ancienne attribution révoquée n'est jamais réactivée.
- Toute nouvelle attribution crée un nouvel enregistrement.

7.7. Désactivation d'un rôle

Les rôles du catalogue ne sont pas supprimés physiquement.

Lorsqu'un rôle est désactivé :

- Il ne peut plus être attribué à de nouveaux comptes.
- Les permissions qu'il accorde sont immédiatement bloquées, y compris pour les attributions existantes.
- Les anciennes attributions restent conservées dans l'historique.
- La désactivation du rôle ne supprime ni les attributions ni les événements d'audit.

La structure exacte du catalogue permettant de désactiver et éventuellement réactiver un rôle reste à concevoir.

8. Conception détaillée de "account_roles"

Cette section regroupe les décisions fonctionnelles confirmées concernant la table "account_roles". Les types SQL définitifs, les contraintes et leur implémentation restent à valider.

8.1. Identifiant de l'attribution

- Chaque attribution possède son propre UUID.
- Cet identifiant est indépendant de l'identifiant du compte et de celui du rôle.
- Deux attributions successives du même rôle possèdent donc deux identifiants différents.
- L'identifiant d'une attribution n'est jamais réutilisé.

8.2. Compte bénéficiaire

- "account_id" référence "accounts.id".
- Il est obligatoire pour une attribution courante.
- Si le compte bénéficiaire est définitivement supprimé, "account_id" devient "NULL".
- L'enregistrement historique de l'attribution est conservé.
- Un identifiant historique pseudonyme commun permet de relier les anciennes attributions d'un même compte supprimé, sans conserver directement son identité personnelle.

La méthode technique de génération et de conservation de cet identifiant devra empêcher autant que possible la réidentification de la personne. Un identifiant pseudonyme ne doit pas être considéré automatiquement comme anonyme.

8.3. Rôle attribué

- "role_id" référence obligatoirement un rôle de la table "roles".
- Les rôles désactivés restent présents dans le catalogue.
- Leur désactivation bloque immédiatement les permissions qu'ils accordent.

8.4. Portée de l'attribution

Un champ "resource_type" identifie le type de ressource, par exemple "shop".

Règles de nullabilité :

- Pour la portée "global", "resource_type" doit être "NULL".
- Pour la portée "module", "resource_type" doit être "NULL".
- Pour la portée "resource", "resource_type" est obligatoire.

Ces règles devront être garanties par des contraintes SQL "CHECK".

8.5. Dates de validité

- "starts_at" est obligatoire et indique le début de validité.
- "expires_at" est facultatif.
- Si "expires_at" est "NULL", l'attribution n'a pas d'expiration automatique.
- Si une expiration est définie, elle doit être postérieure à "starts_at".
- Une attribution temporaire cesse d'accorder ses permissions lorsque sa date d'expiration est atteinte.

8.6. Informations sur l'attribution

Champs prévus :

- "assigned_at" : date et heure obligatoires de l'attribution.
- "assigned_by" : compte responsable de l'attribution.
- "assigned_by_service" : identifiant du service COSYN responsable d'une attribution automatique.
- "assignment_reason" : motif facultatif.
- "assignment_source" : origine de l'attribution.

Valeurs autorisées pour "assignment_source" :

- "admin"
- "system"
- "service"

Règles :

- Si "assignment_source = 'admin'", "assigned_by" est obligatoire et "assigned_by_service" doit être NULL.
- Si "assignment_source = 'system'" ou "'service'", "assigned_by_service" est obligatoire et "assigned_by" peut être NULL.
- "assigned_by_service" identifie précisément le service responsable.
- Les attributions automatiques doivent être enregistrées dans le journal d'audit.
- Ces règles devront être garanties par des contraintes SQL adaptées.

8.7. Révocation

Champs prévus :

- "revoked_at" : date et heure de révocation.
- "revoked_by" : compte responsable de la révocation.
- "revocation_reason" : motif facultatif.

Règles :

- "revoked_at" et "revoked_by" doivent être renseignés ensemble ou rester tous les deux "NULL".
- "revoked_by" référence un compte.
- Si le compte de l'acteur est supprimé, la référence "revoked_by" devient "NULL", sans supprimer l'historique.
- Le motif de révocation est distinct du motif d'attribution.
- Une attribution révoquée ne peut pas être réactivée : une nouvelle attribution doit être créée.

8.8. Calcul de l'état par COSYN

Aucune colonne "status" ne sera stockée dans "account_roles".

COSYN calcule l'état de chaque attribution à partir de ses dates et de ses informations de révocation :

1. Si "revoked_at" est renseigné : "revoked".
2. Sinon, si la date d'expiration est passée : "expired".
3. Sinon, si "starts_at" n'est pas encore atteint : "pending".
4. Sinon : "active".

Le blocage des permissions dû à la suspension du compte ou à la désactivation du rôle est évalué séparément. Il ne doit pas être confondu avec l'état intrinsèque de l'attribution.

8.9. Prévention des doublons et chevauchements

- Il ne doit pas exister deux attributions simultanées du même rôle pour le même compte et dans le même périmètre.
- Les périodes de validité de deux attributions du même rôle, du même compte et du même périmètre ne doivent pas se chevaucher.
- Une nouvelle attribution est autorisée après l'expiration ou la révocation de l'ancienne.
- Toute nouvelle attribution crée toujours un nouvel enregistrement.
- Les anciennes attributions restent dans l'historique.

La solution SQL devra prendre en compte les portées globales, modules et ressources, ainsi que les valeurs "NULL". Une contrainte d'exclusion ou une stratégie équivalente devra garantir l'absence de chevauchement, y compris lorsque plusieurs opérations sont réalisées simultanément.

8.10. Suppression des comptes et conservation historique

Si le compte bénéficiaire est supprimé :

- "account_id" devient "NULL".
- L'enregistrement de l'attribution est conservé.
- L'identifiant historique pseudonyme commun permet de relier les anciennes attributions du même ancien compte.
- Les informations personnelles directes ne doivent pas être conservées uniquement pour maintenir cet historique.

Si le compte de l'acteur ayant attribué ou révoqué un rôle est supprimé :

- "assigned_by" ou "revoked_by" devient "NULL", selon le cas.
- L'attribution et son historique restent conservés.
- Les événements du journal d'audit restent conservés.

Les comportements de suppression devront être définis avec des clés étrangères et des règles adaptées, sans cascade destructive sur l'historique.

9. Journal d'audit des rôles et permissions

Les événements sensibles liés aux rôles et aux permissions doivent être enregistrés dans une table dédiée.

Le journal doit notamment conserver :

- Le type d'opération.
- Le compte concerné, lorsque cette information peut être conservée.
- Le rôle concerné, si applicable.
- Le périmètre concerné.
- L'acteur responsable ou l'origine automatique de l'opération.
- La date et l'heure.
- Le motif éventuel.
- Le lien vers l'événement initial lorsqu'il s'agit d'une correction.

La consultation est limitée au périmètre de responsabilité :

- Administrateurs globaux : historique global.
- Administrateurs de modules : historique de leur module.
- Responsables autorisés : historique de leurs ressources.

Les consultations du journal doivent elles-mêmes être enregistrées.

9.1. Immutabilité et conservation

- Le journal d'audit est immuable, y compris pour les administrateurs globaux.
- Aucun utilisateur ne peut modifier ou supprimer directement un événement.
- Une correction crée un nouvel événement lié à l'événement initial.
- L'auteur et la date de la correction sont conservés.
- Les protections doivent être appliquées au niveau de la base de données et des accès serveur.
- La conservation est prévue à long terme, avec archivage adapté et respect des obligations légales et de protection des données personnelles.

10. Adresses et messagerie COSYN

10.1. Principes

- Un Compte COSYN peut exister sans adresse COSYN.
- La création d'une adresse est facultative et peut être effectuée ultérieurement.
- Chaque compte peut posséder plusieurs adresses, à condition qu'elles soient uniques dans tout l'écosystème.

10.2. Processus de création

1. COSYN propose un identifiant à partir du prénom et du nom.
2. Le système vérifie sa disponibilité.
3. L'utilisateur peut accepter la proposition.
4. Il peut choisir un autre identifiant disponible.
5. Il peut annuler ou reporter la création.
6. L'adresse est attribuée uniquement après confirmation et réservation réussie.

Format prioritaire : "prenomnom@cosyn.com".

10.3. Types d'adresses

Le système distingue :

- Adresse principale.
- Adresse secondaire.
- Alias associé à une boîte existante.
- Adresse indépendante disposant de sa propre boîte.

10.4. Tables prévues

- "user_emails" : adresses associées aux comptes.
- "mailboxes" : références des boîtes indépendantes.
- "email_aliases" : associations entre alias et boîtes.
- "email_provider_accounts" : références nécessaires à l'intégration du fournisseur externe.

Le contenu des messages et les opérations de messagerie seront gérés selon l'architecture du fournisseur retenu.

11. Organisation modulaire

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

12. Sécurité et intégrité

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

Les attributions, révocations, délégations et vérifications de permissions doivent être contrôlées côté serveur.

13. Points restant à concevoir

Avant de préparer les migrations SQL, il faudra préciser :

- Les colonnes et contraintes définitives de toutes les tables.
- Les règles exactes de nullabilité de "resource_type".
- La génération et la conservation de l'identifiant historique pseudonyme.
- La stratégie SQL empêchant les chevauchements d'attributions.
- Le catalogue initial des rôles et permissions.
- Le modèle de propriété des ressources.
- Les règles détaillées de délégation et de révocation.
- La structure définitive du journal d'audit.
- L'identification des acteurs automatiques et des services.
- Les politiques RLS et les fonctions serveur d'autorisation.
- Les mécanismes d'archivage et de sauvegarde.

14. État de conception

- Les décisions principales des tables "accounts", "profiles" et "account_preferences" sont confirmées.
- La conception fonctionnelle de "notification_preferences" est confirmée ; ses mécanismes précis de valeurs par défaut restent à définir.
- Le modèle hybride des rôles est confirmé.
- Les décisions fonctionnelles détaillées de "account_roles" sont documentées dans cette section.
- Les contraintes SQL, les politiques RLS et les fonctions serveur restent à concevoir et à valider.
- Aucune migration SQL fonctionnelle n'est encore validée.

Prochaines étapes :

1. Terminer les points techniques restants sur les rôles et permissions.
2. Finaliser les relations et contraintes de toutes les tables.
3. Vérifier la cohérence du schéma global.
4. Préparer les migrations Supabase.
5. Tester les migrations avant leur adoption.

---

Statut : conception technique en cours.

Projet : COSYN Platform.