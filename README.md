# Sudalpes Stock V3
Déposez index.html et .nojekyll à la racine du dépôt GitHub Pages. Ne publiez pas la base professionnelle.

1. Chargez votre fichier SQLite local (y compris une base exportée par la V2).
2. Cliquez sur **+ Nouveau casier**. Saisissez une marque et un casier (ex. 323C04). Référence, désignation et quantité sont facultatives. Un casier vide peut être rempli ultérieurement avec Modifier.
3. Les codes créés sont mis en majuscules et leur format est contrôlé. Un casier existant ne peut pas être créé à nouveau. Une référence identique dans la même marque déclenche un avertissement.
4. Enregistrez puis exportez la base modifiée. À la session suivante, ouvrez ce nouveau fichier.

Les nouveaux enregistrements sont marqués nouveaux/modifiés et leur provenance est __WEB_LOCAL__ (numéro séquentiel local, pas une ligne Google Sheets). Les fonctionnalités de la V2 restent disponibles. Aucun serveur ni synchronisation automatique avec Drive ou GitHub. SQL.js est chargé depuis jsDelivr.
