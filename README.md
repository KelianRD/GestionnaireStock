# Sudalpes Stock V12 — Supabase

## Installation (projet déjà importé)

1. Dans Supabase → Authentication → Users, créer un utilisateur par e-mail/mot de passe et confirmer son adresse. Copier son UID.
2. Dans SQL Editor, exécuter `INSERT INTO public.utilisateurs_autorises (user_id) VALUES ('TON_UID');` en remplaçant TON_UID. Répéter pour chaque employé autorisé.
3. Exécuter tout le contenu de `activation_v12.sql` une fois dans SQL Editor. Ce complément ne réimporte aucune donnée. Il ajoute les fonctions de lecture et d’écriture atomiques, préserve les règles RLS et l’historique, et désactive les écritures directes des clients dans la table.
4. Publier uniquement `index.html` et `.nojekyll` sur GitHub Pages. L’URL et la publishable key sont déjà configurées. Ne pas publier de sauvegarde `.db`, le script initial d’import ou de clé privée.
5. Ouvrir le site, se connecter, vérifier le nombre d’articles (1 438 au moment de la migration) puis tester un article en attente, l’attribution d’un casier et l’historique. Exporter une sauvegarde après validation.

## Fonctionnement

La base de référence est PostgreSQL sur Supabase. L’inventaire et l’historique sont chargés en mémoire pour que la recherche reste instantanée. Une lecture complète est effectuée à la connexion, après une écriture et toutes les 30 secondes hors formulaire. Le bouton Actualiser force une lecture. Les changements sont enregistrés directement par Supabase; aucun commit ni token GitHub n'est nécessaire. En cas de conflit sur un article ou sur la composition du casier, fermer le formulaire et actualiser avant de recommencer. Une erreur réseau après une écriture peut rendre son résultat incertain : actualiser avant de retenter.

Tous les comptes sont soumis à la liste `utilisateurs_autorises`. Pour retirer un accès : `DELETE FROM public.utilisateurs_autorises WHERE user_id = 'UID';`. Ne pas partager les mots de passe et ne jamais utiliser de clé service_role dans le navigateur. La session est conservée dans l’onglet uniquement. Déconnexion recommandée sur les appareils partagés. Une connexion Internet est requise. Supabase et SQL.js sont chargés depuis jsDelivr (SQL.js uniquement pour la sauvegarde).

La sauvegarde SQLite reconstruit les tables, les index, les vues et les déclencheurs de la base locale V11, avec les données et l'historique récupérés sur Supabase. Elle ne sert pas à remplacer la base en ligne. L'export PDF garde le fonctionnement V11.

## Vérification

Syntaxe JavaScript vérifiée. Tests dans Chromium avec une API simulée et l'inventaire réel (1 438 lignes) : connexion, préremplissage, création en attente, attribution à un casier occupé, retrait groupé et déconnexion. Les fonctions SQL complémentaires et la connexion réelle Supabase/CDN, ainsi que l'export SQLite complet dans le navigateur, restent à valider sur le projet. Aucun changement n'a été exécuté dans le projet Supabase.
