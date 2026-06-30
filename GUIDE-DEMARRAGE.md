# Guide de démarrage — LSG Admin Panel

> Pour Pierre, Creasy, MAGIC700, LEEVIO — aucune connaissance technique requise.

---

## Étape 1 — Ouvrir le Terminal

1. Appuie sur **`Cmd + Espace`** (touche pomme + barre espace)
2. Tape **Terminal**
3. Appuie sur **Entrée**

Une fenêtre noire (ou blanche) s'ouvre. C'est le Terminal. Ne t'inquiète pas, tu vas juste copier-coller deux commandes.

---

## Étape 2 — Aller dans le bon dossier

Dans le Terminal, tape exactement ceci et appuie sur Entrée :

```
cd ~/haha
```

> `cd` = "aller dans". `~/haha` = ton dossier haha sur le Mac.

Tu ne verras rien de spécial — c'est normal. Le curseur passe juste à la ligne.

---

## Étape 3 — Lancer le serveur

Tape ceci et appuie sur Entrée :

```
bash server.sh
```

Tu verras quelque chose comme ça s'afficher :

```
  🎵 LSG — Serveur local
  ────────────────────────────────
  Vitrine  → http://localhost:8080/lsg_vitrine_mobile.html
  Admin    → http://localhost:8080/lsg-admin.html
```

**Le serveur tourne.** Laisse cette fenêtre Terminal ouverte pendant que tu travailles.

---

## Étape 4 — Ouvrir l'admin panel

Ouvre ton navigateur (Chrome, Safari, Firefox) et colle cette adresse dans la barre en haut :

```
http://localhost:8080/lsg-admin.html
```

Tu arrives sur le **LSG Admin Panel**.

---

## Étape 5 — Modifier le contenu

Dans la colonne de gauche, clique sur la section que tu veux modifier :

| Section | Ce que tu peux changer |
|---|---|
| **Stats** | Les 4 chiffres (Artistes, Releases, Party, Villes) |
| **Featured** | La release mise en avant (cover, titre, liens Spotify) |
| **Actus** | Les nouvelles affichées dans le feed |
| **Portfolio** | Les créations visuelles |
| **Events** | La timeline des événements + le countdown |
| **Shop** | Les produits, prix, tailles |
| **Artistes** | Le roster, discographie, liens |
| **Marquee** | Le texte défilant du hero |

Modifie ce que tu veux dans les champs, puis clique **💾 Sauvegarder** en haut à droite.

---

## Étape 6 — Appliquer les changements sur la vitrine

Quand tu cliques Sauvegarder, le fichier **`lsg-data.json`** se télécharge automatiquement.

1. Va dans ton dossier Téléchargements
2. Tu vois `lsg-data.json` — fais-le glisser dans ton dossier **haha**
3. Une popup te demande si tu veux remplacer — clique **Remplacer**
4. Ouvre la vitrine dans ton navigateur :
   ```
   http://localhost:8080/lsg_vitrine_mobile.html
   ```
5. Appuie sur **`Cmd + R`** pour rafraîchir — tes changements apparaissent

---

## Étape 7 — Arrêter le serveur

Quand tu as fini, retourne dans le Terminal et appuie sur **`Ctrl + C`**.

Le serveur s'arrête. Tu peux fermer le Terminal.

---

## Pour la prochaine fois

Les étapes se résument à :

1. `Cmd + Espace` → Terminal → Entrée
2. `cd ~/haha` → Entrée
3. `bash server.sh` → Entrée
4. Ouvre `http://localhost:8080/lsg-admin.html`

---

## Partage avec les membres LSG

Pour que Creasy, MAGIC700 ou LEEVIO puissent aussi modifier le contenu :

1. Mets le dossier **haha** dans un **iCloud Drive partagé** ou **Dropbox**
2. Chaque membre suit exactement ce même guide sur son Mac
3. Le `lsg-data.json` partagé est la source commune — quand quelqu'un le met à jour, tout le monde est synchronisé au prochain lancement

---

## Problèmes fréquents

**"command not found" quand je tape `bash server.sh`**
→ Tu n'es pas dans le bon dossier. Retape `cd ~/haha` puis réessaie.

**La page ne s'ouvre pas dans le navigateur**
→ Le serveur n'est peut-être pas lancé. Vérifie que le Terminal affiche bien le message de démarrage.

**Mes changements n'apparaissent pas sur la vitrine**
→ Tu n'as peut-être pas remplacé le `lsg-data.json`. Recommence l'Étape 6.

**Le Terminal se ferme tout seul**
→ Le serveur s'est arrêté. Relance-le depuis l'Étape 2.
