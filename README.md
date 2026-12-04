# Sudalpes Stock — GitHub Pages

Application statique HTML/CSS/JavaScript. Aucun serveur Python.

1. Créez un dépôt GitHub et ajoutez `index.html`, `.nojekyll` et ce README à la racine.
2. Dans Settings > Pages, choisissez Deploy from a branch, main, / (root).
3. Ouvrez le site publié puis choisissez votre fichier `sudalpes.db` depuis votre ordinateur.

**Confidentialité : ne publiez pas la base réelle dans le dépôt.** Elle contient les données de l’entreprise. La page lit le fichier localement via sql.js (WebAssembly). Le moteur est chargé depuis jsDelivr (connexion Internet requise au chargement). Pour un usage hors ligne ou sans CDN, hébergez vous-même sql-wasm.js et sql-wasm.wasm et adaptez les deux chemins dans index.html. La base n’est pas synchronisée avec Google Sheets et reste en lecture seule.
