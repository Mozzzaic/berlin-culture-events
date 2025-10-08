# 🎵 Events Berlin - Musique & Culture

Application web pour centraliser et découvrir tous les événements musicaux et culturels à Berlin.

## 📋 Fonctionnalités

- Affichage de tous les événements (musique, clubs, concerts)
- Filtrage par genre musical (sélection interactif dans la console)
- Tri chronologique (les événements sont ordonnés par date)
- Design moderne et responsive (grille, cartes, tags)
- Informations complètes (lieu, prix, capacité, description, image si présente)

## 🛠️ Technologies

- Ruby (traitement des données CSV)
- HTML/CSS (interface utilisateur)
- Notion (source des données exportées)

## ✅ Prérequis

- Ruby 2.6+ installé (macOS en fournit une version par défaut)
- Aucune gem additionnelle nécessaire

## 🚀 Installation

1. Cloner le dépôt :
   ```bash
   git clone <URL_DU_REPO>
   ```
2. Aller dans le dossier :
   ```bash
   cd projet-events-berlin
   ```

## ▶️ Utilisation

Générer la page HTML et choisir un genre (interaction console) :
```bash
ruby app.rb
```

- Le script affiche la liste des genres (ex: 1 = Techno). Saisissez un numéro ou un libellé de genre.
- Le fichier `index.html` est généré à la racine du projet.
- Ouvrir la page :
```bash
open index.html
```

Exécution non interactive (ex: choisir « 1 ») :
```bash
printf "1\n" | ruby app.rb
```

## 📂 Données

Les données CSV sont stockées dans le dossier `data/` et proviennent d’un export Notion.
Les colonnes utilisées par l’application correspondent aux entêtes suivantes :
- Events: `Title`, `Date`, `Time`, `Price`, `Capacity`, `Description`, `Image URL`, `Venue`
- Venues: `Name`
- Genres: `Label`
- Event Genres: `Event`, `Genre`

## 🧭 Notes

- Les dates sont interprétées en français (ex: « 6 juin 2025 ») et les événements sont triés par date.
- Si aucun événement ne s’affiche en console, il est possible que tous soient passés par rapport à la date du jour. La page HTML liste néanmoins tous les événements triés.

## 📜 Licence

MIT


