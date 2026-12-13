COSYN — PROJECT CONTEXT

1. Identité du projet

Nom : COSYN Platform

Mission :

Rendre les services numériques essentiels  plus accessibles à tous les Haïtiens et connecter les personnes, les entreprises et les connaissances au sein d'un même écosystème.

Vision : construire un écosystème numérique intégré, accessible, modulaire et évolutif.

COSYN est une seule plateforme composée de plusieurs modules interconnectés, et non un ensemble de plateformes indépendantes.

2. Architecture générale

- Architecture : modulaire.
- Base de données : PostgreSQL centrale.
- Backend : Supabase.
- Authentification : Supabase Auth.
- Sécurité : Row Level Security (RLS).
- Messagerie électronique : fournisseur externe.
- Dépôt principal : https://github.com/daaremersonjeanpierre-bit/Cosyn-platform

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
- Identifiant : UUID provenant de "auth.users.id".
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

Préférences

- Table : "account_preferences".
- Langue par défaut : créole haïtien ("ht").
- Thème par défaut : clair ("light").
- Thèmes disponibles : "light", "dark", "system".
- Fuseau horaire : détection automatique de l'appareil, avec "America/Port-au-Prince" comme valeur de secours.
- Les préférences peuvent être modifiées par l'utilisateur.

Notifications

- Table prévue : "notification_preferences".
- Préférences organisées par module et catégorie.
- Chaque module définit ses propres catégories et valeurs par défaut.
- L'utilisateur peut personnaliser ses préférences.
- La structure doit permettre l'ajout de nouveaux modules sans modifier constamment le schéma SQL.

Rôles et permissions

- Modèle hybride à trois portées : globale, module et ressource.
- Tables prévues : "roles", "permissions", "role_permissions" et "account_roles".
- Un même Compte COSYN peut posséder plusieurs rôles simultanément.
- Les rôles peuvent être permanents ou temporaires.
- Les administrateurs globaux, administrateurs de modules et responsables autorisés de ressources peuvent attribuer des rôles, chacun dans son périmètre.
- Les permissions des rôles actifs sont cumulatives dans leurs périmètres respectifs.
- Les restrictions de sécurité explicites priment sur les autorisations ordinaires.
- La suspension d'un compte bloque toutes ses permissions sans supprimer ses rôles.
- Une révocation conserve l'attribution dans l'historique avec le statut "revoked".
- Une nouvelle attribution crée un nouvel enregistrement.
- La consultation du journal d'audit est limitée au périmètre de responsabilité.
- Le journal est immuable, y compris pour les administrateurs globaux.
- Les corrections sont enregistrées comme de nouveaux événements.
- La conservation est indéfinie, avec archivage adapté et respect des obligations applicables.
- Les opérations sensibles sont contrôlées côté serveur.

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
- "docs/architecture/database.md" : conception de la base de données.
- "docs/PROJECT_CONTEXT.md" : contexte et état du projet.
- "docs/decisions/" : historique des décisions techniques.

6. État actuel du développement

Phase actuelle : conception technique et préparation de l'implémentation.

Décisions principales sur les comptes, profils et préférences confirmées.

Aucune migration SQL fonctionnelle n'a encore été mise en place.

Les structures exactes des rôles, permissions, notifications et adresses électroniques restent à finaliser.

Les décisions fonctionnelles sur les comptes, profils, préférences et le modèle de rôles et permissions sont confirmées. Les détails SQL, les contraintes, les politiques RLS et les fonctions serveur du système de rôles restent à concevoir.

Aucune migration SQL fonctionnelle n'a encore été mise en place.

7. Règles de collaboration

1. Consulter ce document avant de reprendre le projet.
2. Vérifier les fichiers concernés dans GitHub avant toute modification.
3. Ne pas présenter une proposition comme une décision confirmée.
4. Documenter les décisions validées dans GitHub.
5. Transformer progressivement la conception en code fonctionnel.
6. Vérifier chaque modification après son enregistrement.
7. Mettre à jour ce document à la fin de chaque session.

8. Prochaine étape

1. Actualiser "docs/architecture/database.md".
2. Finaliser la conception des rôles et permissions.
3. Finaliser les relations et contraintes des tables.
4. Préparer les premières migrations SQL Supabase.
5. Tester les migrations avant de poursuivre.

Règle fondamentale : GitHub constitue la référence technique du projet.