COSYN — PROJECT CONTEXT

1. Identité du projet

Nom : COSYN Platform

Mission :

Rendre les services numériques essentiels plus accessibles à tous les Haïtiens et connecter les personnes, les entreprises et les connaissances au sein d'un même écosystème.

Vision : construire un écosystème numérique intégré, accessible, modulaire et évolutif.

COSYN est une seule plateforme composée de plusieurs modules interconnectés, et non un ensemble de plateformes indépendantes.

2. Architecture générale

- Architecture : modulaire.
- Base de données : PostgreSQL centrale.
- Backend : Supabase.
- Authentification : Supabase Auth.
- Sécurité : Row Level Security (RLS).
- Messagerie électronique : fournisseur externe.

3. Modules prévus

- Compte COSYN
- COSYN Mail
- COSYN Search
- COSYN Encyclopedia
- COSYN Maps
- COSYN Market
- COSYN Contributor
- COSYN Portal

4. Décisions confirmées

Compte COSYN

- Table principale : "accounts".
- Identifiant UUID provenant de "auth.users.id".
- Création automatique par trigger après la création d'un utilisateur Supabase Auth.
- États : "pending", "active", "suspended", "closed".
- Fermeture : suppression définitive demandée par l'utilisateur, avec procédure sécurisée à concevoir.
- Une adresse COSYN n'est pas obligatoire pour posséder un compte.

Profils

- Table : "profiles".
- Un profil par compte.
- Prénom et nom obligatoires.
- Nom public ("display_name") obligatoire.
- Avatar et biographie facultatifs.
- Le nom public peut être différent du prénom et du nom.
- Le nom public n'est pas nécessairement unique.
- Les informations privées ne sont pas exposées automatiquement.

Préférences

- Table : "account_preferences".
- Langue par défaut : créole haïtien ("ht").
- Thème par défaut : clair ("light").
- Thèmes disponibles : "light", "dark", "system".
- Fuseau horaire : détection automatique de l'appareil, avec "America/Port-au-Prince" comme valeur de secours.
- L'utilisateur peut modifier ses préférences.

Notifications

- Table : "notification_preferences".
- Préférences organisées par module et catégorie.
- Chaque module définit ses catégories et ses valeurs par défaut.
- L'utilisateur peut personnaliser ses préférences.
- La structure doit permettre l'ajout de nouveaux modules sans modification constante du schéma SQL.

Rôles et permissions

- Modèle hybride à trois portées : globale, module et ressource.
- Tables : "roles", "permissions", "role_permissions" et "account_roles".
- Un même Compte COSYN peut posséder plusieurs rôles simultanément.
- Les attributions peuvent être permanentes ou temporaires.
- Les permissions des rôles actifs sont cumulatives dans leurs périmètres respectifs.
- Les restrictions de sécurité explicites priment sur les autorisations ordinaires.
- Les administrateurs globaux, administrateurs de modules et responsables autorisés de ressources peuvent attribuer des rôles dans leurs périmètres respectifs.
- La suspension d'un compte bloque ses permissions sans supprimer ses attributions.
- Une révocation conserve l'ancienne attribution dans l'historique.
- Toute nouvelle attribution crée un nouvel enregistrement.
- Les rôles désactivés ne peuvent plus être attribués et leurs permissions sont immédiatement bloquées.
- Les rôles ne sont pas supprimés physiquement du catalogue.
- Le journal d'audit est immuable et sa consultation est limitée au périmètre de responsabilité.
- Les opérations sensibles sont contrôlées côté serveur.

Décisions détaillées confirmées pour "account_roles"

Identité et historique

- Chaque attribution possède son propre UUID.
- "account_id" référence le compte bénéficiaire.
- Si le compte bénéficiaire est supprimé, "account_id" devient "NULL".
- L'attribution historique reste conservée.
- Un identifiant historique pseudonyme commun permet de relier les anciennes attributions d'un même compte supprimé, sans conserver directement son identité personnelle.
- "role_id" référence le rôle attribué.

Portées

- "scope_type" accepte "global", "module" et "resource".
- Portée globale : "module_key" et "resource_id" sont "NULL".
- Portée module : "module_key" obligatoire et "resource_id" "NULL".
- Portée ressource : "module_key" et "resource_id" obligatoires.
- "resource_type" est prévu pour identifier le type de ressource ; ses règles de nullabilité restent à préciser.

Dates et attribution

- "starts_at" est obligatoire.
- "expires_at" est facultatif ; "NULL" signifie sans expiration automatique.
- Une date d'expiration doit être postérieure à "starts_at".
- "assigned_at" est obligatoire.
- "assigned_by" identifie l'acteur et peut être "NULL" pour une attribution automatique.
- "assignment_reason" est facultatif.
- "assignment_source" accepte "admin", "system" et "service".
- Si "assignment_source = 'admin'", "assigned_by" est obligatoire.
- Les attributions automatiques doivent être enregistrées dans le journal d'audit.

Révocation et calcul de l'état

- "revoked_at" et "revoked_by" sont renseignés ensemble ou restent tous les deux "NULL".
- "revocation_reason" est facultatif.
- Aucune colonne "status" n'est stockée dans "account_roles".
- COSYN calcule l'état : révoqué, expiré, en attente ou actif.
- La suspension du compte et la désactivation du rôle bloquent les permissions sans modifier l'état intrinsèque de l'attribution.

Doublons et périodes

- Pas de doubles attributions simultanées du même rôle dans le même périmètre pour le même compte.
- Pas de périodes de validité qui se chevauchent pour le même rôle, compte et périmètre.
- Une nouvelle attribution est autorisée après expiration ou révocation de l'ancienne.
- Une nouvelle attribution crée toujours un nouvel enregistrement.
- Les anciennes attributions restent dans l'historique.

Suppression

- Si le compte bénéficiaire est supprimé, "account_id" devient "NULL", mais l'historique reste conservé.
- Si le compte de l'acteur est supprimé, "assigned_by" ou "revoked_by" devient "NULL".
- Les enregistrements historiques et les événements d'audit restent conservés.

Adresses COSYN

- Un compte peut posséder plusieurs adresses COSYN.
- Chaque adresse doit être globalement unique.
- La création d'une adresse est facultative.
- L'utilisateur peut accepter une proposition, choisir un autre identifiant, annuler ou reporter.
- Une adresse n'est attribuée qu'après confirmation et réservation réussie.
- Les alias doivent être distingués des boîtes indépendantes.
- Le service de messagerie repose sur un fournisseur externe.

5. Documents de référence

- "docs/architecture/overview.md" : architecture générale.
- "docs/architecture/database.md" : conception de la base de données et décisions détaillées.
- "docs/PROJECT_CONTEXT.md" : contexte et état du projet.
- "docs/decisions/" : historique des décisions techniques.

6. État actuel du développement

Phase actuelle : conception technique et préparation de l'implémentation.

Les décisions fonctionnelles concernant les comptes, profils, préférences et le modèle de rôles sont confirmées.

La conception fonctionnelle détaillée de "account_roles" est documentée dans "docs/architecture/database.md".

Les contraintes SQL exactes, les politiques RLS, les fonctions serveur, le catalogue initial des rôles et permissions et certains mécanismes d'historique restent à concevoir.

Aucune migration SQL fonctionnelle n'a encore été mise en place.

7. Règles de collaboration

1. Consulter ce document avant de reprendre le projet.
2. Vérifier les fichiers concernés dans GitHub avant toute modification.
3. Ne jamais présenter une proposition comme une décision confirmée.
4. Documenter les décisions validées dans GitHub.
5. Regrouper les décisions avant les mises à jour documentaires afin d'éviter les oublis.
6. Vérifier chaque modification après son enregistrement.
7. Mettre à jour ce document à la fin de chaque étape cohérente.
8. Ne pas commencer une nouvelle étape importante avant d'avoir sauvegardé les décisions de l'étape précédente.

8. Prochaines étapes

1. Terminer les points techniques restants sur "account_roles".
2. Finaliser le catalogue des rôles et permissions.
3. Définir les contraintes et relations SQL.
4. Concevoir les politiques RLS et les fonctions serveur.
5. Préparer les migrations SQL Supabase.
6. Tester les migrations avant leur adoption.

Règle fondamentale : GitHub constitue la référence technique officielle du projet.