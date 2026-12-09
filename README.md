# Sudalpes Stock V9 — Base commune

## Installation GitHub Pages

**Attention :** la base contient les données professionnelles réelles. En la publiant sur un site GitHub Pages public, elle devient téléchargeable par tous les internautes, y compris si le dépôt est privé mais le site public. Ne publiez ces données qu’avec l’autorisation de votre entreprise. Ce projet n'ajoute pas d'authentification de consultation.

1. Déposez `index.html`, `sudalpes.db` et `.nojekyll` à la racine du dépôt, sur la branche `main` (ou configurez la branche et le chemin ci-dessous). Ne téléversez pas le ZIP lui-même.
2. Activez GitHub Pages depuis `main`, dossier `/ (root)`.
3. Ouvrez le site HTTPS : la base se charge automatiquement. Aucun sélecteur d'importation n'est présent.
4. La base unique incluse est une copie octet pour octet de `sudalpes_v6.db` fournie le 9 décembre 2026 : 1 428 enregistrements et 53 événements historiques, sans suppression ni modification.

Sur une URL standard `https://PROPRIETAIRE.github.io/DEPOT/`, l'application détecte le dépôt automatiquement. Si vous utilisez un domaine personnalisé ou une autre branche, éditez `SHARED_CONFIG` dans `index.html` :

```js
const SHARED_CONFIG={owner:'PROPRIETAIRE',repo:'DEPOT',branch:'main',path:'sudalpes.db'};
```

Le fichier de secours accessible sur le site doit toujours s'appeler `sudalpes.db` et être placé à côté de `index.html`. L’application privilégie la dernière version de la base obtenue par l'API GitHub (dépôt public). Si celle-ci est inaccessible, elle charge la copie publiée sur Pages avec un avertissement : celle-ci peut être en retard. Le bouton **Actualiser la base** relit la version commune ; il demande confirmation avant d'abandonner les modifications non publiées. Un hébergement HTTP(S) est nécessaire ; ouvrir `index.html` directement depuis un dossier local n'est pas garanti.

## Enregistrement partagé

Les fonctions d'édition habituelles restent identiques. Une modification dans le navigateur n'est pas encore un changement partagé.

1. Modifiez les articles comme en V8.
2. Cliquez sur **Publier les modifications** dans le panneau Base commune.
3. Vérifiez le dépôt affiché. Saisissez votre propre jeton GitHub fine-grained avec uniquement le dépôt concerné et la permission Repository permissions > Contents > Read and write. Le compte doit avoir le droit de modifier la branche. Créez un jeton de durée limitée sur https://github.com/settings/personal-access-tokens. N'utilisez pas un jeton large, partagé ou de compte administrateur.
4. Confirmez : l'application envoie à l'API officielle GitHub une mise à jour du fichier `sudalpes.db` et crée un commit. Aucun jeton n'est inclus dans les fichiers ou enregistré dans localStorage. Il est effacé du formulaire et n'est utilisé que le temps de la requête. Chaque éditeur a besoin de son propre droit d'écriture. La lecture publique ne nécessite pas de jeton.
5. Les autres utilisateurs cliquent sur Actualiser la base ou rouvrent le site pour consulter la dernière version. La publication sur Pages peut prendre un délai supplémentaire.

Le moteur SQL.js 1.13.0 reste chargé depuis jsDelivr comme dans les versions précédentes. Avant de saisir un jeton, utilisez exclusivement votre propre site de confiance ; pour réduire le risque lié aux dépendances externes, il est recommandé d'héberger soi-même une copie vérifiée de `sql-wasm.js` et `sql-wasm.wasm` de SQL.js 1.13.0, et de remplacer l'adresse du script et `locateFile` dans le HTML par des chemins relatifs. Si vous ne souhaitez pas entrer de jeton dans le site, utilisez l'export SQLite et téléversez manuellement le fichier renommé `sudalpes.db` via GitHub après vous être assuré que personne n'a publié depuis votre chargement. N'écrasez pas une version plus récente.

## Protection contre les conflits et sauvegarde

Le SHA Git de la version chargée est comparé à celui de la version distante avant toute publication. La requête de mise à jour inclut également ce SHA ; une version concurrente n'est pas écrasée automatiquement. En cas de conflit, les modifications restent dans le navigateur. Exportez-les comme sauvegarde, actualisez la base et réappliquez-les sur la nouvelle version. Aucune fusion automatique des fichiers SQLite n'est effectuée. Si une requête échoue, vérifiez le dépôt avant de réessayer.

**Exporter SQLite (sauvegarde)** reste disponible, sans annuler l'indicateur de changements non publiés. Le fichier exporté est une copie, et non une deuxième base partagée. L'avertissement de fermeture reste actif jusqu'à publication ou abandon explicite des changements. L'application n'est pas connectée à Google Drive. La lecture directe par l'API Contents est conçue pour la taille actuelle de la base (< 1 Mo) ; au-delà, adapter la récupération des fichiers volumineux.

## Export PDF
Cliquez sur **Exporter en PDF**, puis sélectionnez l’inventaire complet ou les résultats filtrés (toutes les pages). Cliquez sur **Créer le PDF** et choisissez **Enregistrer au format PDF** dans la fenêtre d’impression du navigateur. Le rapport est au format A4 portrait par défaut, avec option paysage, en-têtes répétés et numéros de page sur les navigateurs compatibles. Choisissez la même orientation dans la boîte d’impression, papier A4 et échelle 100 % / taille réelle. La mise en page compacte utilise des caractères de 10 pt et des marges réduites. La pagination dépend de la longueur des désignations et du navigateur. Il reprend les données en mémoire, y compris les modifications non exportées. Aucun fichier n’est envoyé sur Internet. Le PDF ne remplace pas l’export de la base SQLite.

## Activité récente (V5)
L’onglet Activité récente affiche chaque création, modification et libération avec date et heure, du plus récent au plus ancien. Filtrez par période (aujourd’hui, 7 jours, 30 jours, tout l’historique) et type d’action, ou recherchez un casier, une référence ou une marque. Les anciens marquages sans date sont consultables à part. La date de dernière modification est également visible dans l’inventaire et le PDF.

La migration est automatique à l’ouverture : deux colonnes facultatives `cree_le`, `modifie_le`, une table `historique_casiers` et des déclencheurs SQLite sont ajoutés sans effacer les données. Les dates historiques inconnues restent NULL. Les horodatages UTC sont affichés en heure locale ; ils dépendent de l’horloge de l’appareil. Les modifications effectives uniquement sont journalisées. Pour conserver l’historique partagé, publiez la base après les modifications. Conservez une copie de sauvegarde. Les modifications simultanées ne fusionnent pas automatiquement.

## Retrait des tags (V7)
Dans Inventaire, sélectionnez **Nouveaux / modifiés**. Le bouton **Retirer le tag** est disponible à côté de Modifier sur chaque ligne marquée et dans le formulaire de modification. Il met uniquement `nouveau` à 0, sans toucher aux dates ni à l’historique. Une vraie modification ultérieure remet automatiquement le tag.

**Retirer tous les tags (N)** agit sur toute la base, indépendamment de la marque, du texte de recherche et de la pagination. Une confirmation indique le nombre d’enregistrements concernés. Les lignes démarquées disparaissent du filtre Nouveaux / modifiés, mais restent dans l’inventaire et dans l’historique daté. Les anciens marquages sans date ne sont plus affichés dans la vue des anciens marquages une fois retirés. Publiez la base pour partager ces changements.

## Plusieurs références par casier (V8)
Depuis Modifier, la liste des articles du casier apparaît sous le formulaire. Cliquez sur **+ Ajouter une référence** pour ouvrir un formulaire prérempli avec le même code casier. Enregistrez d’abord les éventuels changements de l’article en cours. Depuis **+ Nouveau casier**, saisir un code déjà connu affiche son contenu et permet d’ajouter une référence après confirmation, sans écraser les autres. Un emplacement libre existant est réutilisé. Le même code peut être partagé par des marques différentes. Une référence identique pour la même marque déclenche un avertissement, mais l’ajout reste possible.

Les articles restent indépendants et sont affichés sur des lignes distinctes. Les casiers partagés indiquent le nombre d’articles. Retirer un article d’un casier partagé conserve les autres et journalise le retrait. Le retrait du dernier article laisse un emplacement libre. Les anciens enregistrements vides redondants sont conservés dans SQLite mais masqués dans l’inventaire courant et le PDF complet ; les anciens tags restent accessibles via le filtre Nouveaux / modifiés. Le compteur des casiers libres compte les emplacements physiques distincts, et seulement ceux qui ne contiennent aucun article.

La migration automatique conserve les identifiants, les données et l’historique existants. Elle ajoute un déclencheur de journalisation des suppressions et adapte la vue SQL `casiers_libres`. La vue `casiers_partages` recense les emplacements contenant plusieurs articles. Les nouveaux articles sont tagués et horodatés. Les autres articles ne sont pas modifiés lors d’un ajout ou d’un retrait individuel. Publiez vos changements et exportez une sauvegarde si nécessaire. Ne revenez pas aux anciennes versions pour modifier les casiers partagés.


## Vérifications V9
Syntaxe JavaScript vérifiée avec Node. Intégrité et identité de la base source vérifiées. Chargement, mise à jour SQLite, conservation de l’historique, publication et refus d’un conflit testés avec un adaptateur SQLite et une API GitHub simulée. La navigation Chromium a été bloquée dans cet environnement : pas de test réel du CDN SQL.js, de GitHub Pages ni du commit distant.
