# Audit LSG — Vitrine + Admin Backend
> Analyse complète : bugs, UX/UI, frontend, backend, code review
> Date : 2026-06-28

---

## 1. Comment ça fonctionne — Vue d'ensemble

### La vitrine (`lsg_vitrine_mobile.html`)

C'est un **site one-page HTML/CSS/JS monofichier** (~1 900 lignes, zéro dépendance externe). Architecture :

**Au démarrage**, le script exécute dans cet ordre :
1. `initTheme()` — IIFE synchrone, lit le localStorage et applique le dark/light mode avant tout rendu pour éviter le flash
2. `initData()` — IIFE **asynchrone** : tente de charger `lsg-data.json` via `fetch()`. Si ça marche, les données JSON remplacent `LSG_DATA` inline. Si ça échoue (hors-ligne, pas de serveur), les données inline servent de fallback silencieux.
3. `renderAll()` — appelé à la fin de `initData()`, injecte le HTML de toutes les sections dynamiques
4. Les `IntersectionObserver` sont déjà actifs (ils s'enregistrent de manière synchrone dès le chargement du script)

**`LSG_DATA`** est l'objet central. Il contient 8 sections : `stats`, `featured`, `news`, `portfolio`, `events`, `products`, `artists`, `marquee`. Toutes les fonctions `render*()` lisent uniquement cet objet — jamais le HTML directement.

**Le pattern data-action** : un seul `addEventListener('click')` global intercepte tous les clics. Il lit `el.dataset.action` et dispatch vers la bonne fonction. Ça évite d'avoir des `onclick` partout dans le HTML statique.

**Les deux observers** :
- `navObserver` : detecte quelle section est visible et met l'état actif sur la pill nav + bottom nav
- `fadeObserver` : déclenche les animations `.fade-in → .visible` au scroll

---

### Le backend (`lsg-admin.html` + `lsg-data.json`)

`lsg-admin.html` est un **deuxième site one-page** qui joue le rôle de CMS. Il charge `lsg-data.json` au démarrage via `fetch()`. Chaque section de l'admin correspond exactement à une clé de `LSG_DATA`.

**Flux d'édition** :
```
Admin ouvre → fetch lsg-data.json → remplit les formulaires → édite → 
clique Sauvegarder → télécharge lsg-data.json → remplace le fichier dans haha/ → 
Vitrine recharge → fetch le nouveau JSON → re-render
```

**`lsg-data.json`** est la source de vérité opérationnelle. Le fichier inline dans la vitrine est le fallback hors-ligne.

---

## 2. Bugs identifiés

### 🔴 CRITIQUE — Bug #1 : fadeObserver ne voit pas les éléments rendus dynamiquement

**Symptôme** : les éléments `.fade-in` injectés par `renderAll()` (news items, artistes, portfolio, timeline) ne s'animent jamais au scroll — ils restent invisibles ou visibles d'un coup sans animation.

**Cause** : le `fadeObserver` s'enregistre de façon synchrone à la ligne 1892 :
```js
document.querySelectorAll('.fade-in').forEach(el => fadeObserver.observe(el));
```
Mais `renderAll()` s'exécute à l'intérieur de l'IIFE async `initData()`, donc **après** cette ligne. Au moment où l'observer s'enregistre, les éléments dynamiques n'existent pas encore dans le DOM. Il observe uniquement les quelques `.fade-in` hardcodés dans le HTML statique.

**Fix** : déplacer la ligne d'enregistrement du fadeObserver à l'intérieur de `renderAll()`, à la toute fin, après que tous les éléments sont injectés :
```js
function renderAll() {
  renderStats(); renderFeatured(); renderNews(); renderPortfolio();
  renderTimeline(); renderShopGrid(); renderArtists(); renderMarquee();
  // Observer les .fade-in nouvellement injectés
  document.querySelectorAll('.fade-in').forEach(el => fadeObserver.observe(el));
}
```

---

### 🔴 CRITIQUE — Bug #2 : Countdown définitivement commenté

**Symptôme** : les 4 cellules du countdown (Jours, Heures, Minutes, Secondes) affichent `—` en permanence, même si une date est définie dans le JSON.

**Cause** : le code du countdown (lignes 1742–1755) est entièrement commenté. Même si tu mets une `targetDate` dans l'admin, rien ne s'active. La conversion de `events.hero` dans `initData()` est bien présente, mais le timer n'est jamais lancé.

**Fix** : décommenter et déplacer l'appel dans `renderAll()` ou après :
```js
function initCountdown() {
  const date = LSG_DATA.events?.hero?.targetDate;
  if (!date) return;
  const TARGET = new Date(date);
  function tick() {
    const diff = TARGET - new Date();
    if (diff <= 0) { ['cd-d','cd-h','cd-m','cd-s'].forEach(id => $(id).textContent = '0'); return; }
    $('cd-d').textContent = Math.floor(diff / 864e5);
    $('cd-h').textContent = String(Math.floor((diff % 864e5) / 36e5)).padStart(2,'0');
    $('cd-m').textContent = String(Math.floor((diff % 36e5) / 6e4)).padStart(2,'0');
    $('cd-s').textContent = String(Math.floor((diff % 6e4) / 1e3)).padStart(2,'0');
  }
  tick(); setInterval(tick, 1000);
}
// Ajouter dans renderAll() : initCountdown();
```

---

### 🟠 IMPORTANT — Bug #3 : Format `products` incohérent entre admin et vitrine

**Symptôme** : silencieux pour l'instant mais fragile.

**Cause** : la vitrine stocke `products` comme un **objet** `{ "tee-lsg": {...}, "hoodie-lsg": {...} }`. L'admin et le JSON stockent `products` comme un **tableau** `[{ id: "tee-lsg", ... }]`. Une conversion est faite dans `initData()`, mais elle est appliquée après `Object.assign(LSG_DATA, json)` qui écrase d'abord `LSG_DATA.products` avec le tableau brut. Si `renderShopGrid()` était appelé entre les deux, le `Object.entries()` planterait.

**Fix** : unifier le format. Le plus propre est de passer la vitrine au format tableau et d'adapter `renderShopGrid()` et `openProduct()`.

---

### 🟠 IMPORTANT — Bug #4 : URLs de discographie non éditables dans l'admin

**Symptôme** : tu peux changer l'année, le titre, le type d'une release dans l'admin, mais pas l'URL Spotify.

**Cause** : dans `renderArtists()` du fichier admin, il n'y a pas de champ `<input>` pour l'URL de chaque release de discographie. La fonction `collectArtists()` récupère bien `_.url` mais depuis l'objet DATA existant (pas depuis le DOM). L'URL reste figée à la valeur du dernier chargement.

**Fix** : ajouter un champ URL dans le formulaire disc-item du rendu artiste dans l'admin, avec `data-ar-dy-${i}-url="${di}"`.

---

### 🟡 MINEUR — Bug #5 : Formulaire partenaire ne soumet rien

**Symptôme** : le formulaire partenaire affiche un faux succès mais les données sont perdues.

**Cause** : `handlePartnerForm()` remplace le DOM par un message de succès, les données ne sont jamais envoyées nulle part. C'est un chantier ouvert connu, mais quelqu'un qui utilise vraiment le formulaire perd sa demande.

**Fix temporaire** : afficher un message d'erreur honnête ("Formulaire en cours de connexion — contactez-nous directement") plutôt qu'un faux succès.

---

### 🟡 MINEUR — Bug #6 : Données inline désynchronisées du JSON

**Symptôme** : si le serveur tombe ou si la vitrine est ouverte en `file://`, elle affiche les données inline — qui ont 4 stats (Artistes, Releases, Party, Villes) alors que le JSON actuel n'en a plus que 2, et a des artistes/news différents.

**Cause** : les données inline dans `lsg_vitrine_mobile.html` sont la version originale, jamais mises à jour. Le JSON est à jour mais le fallback ne l'est pas.

**Fix** : après chaque session d'édition dans l'admin, copier le JSON final dans les données inline de la vitrine (ou scripter cette synchro).

---

### 🟡 MINEUR — Bug #7 : Injection HTML possible dans les render functions

**Symptôme** : silencieux.

**Cause** : toutes les `render*()` injectent les champs directement dans `innerHTML` sans échappement :
```js
el.innerHTML = LSG_DATA.news.map(n => `<div>${n.title}</div>`).join('');
```
Si `n.title` contient `<script>alert(1)</script>`, ça s'exécute. Dans le contexte actuel (fichier local, édition perso), le risque est quasi nul. Mais si la vitrine est hébergée et que `lsg-data.json` est modifiable par plusieurs personnes, c'est un vecteur XSS.

**Fix** : ajouter une fonction `sanitize(str)` utilisant `DOMParser` ou un simple `textContent` assignment.

---

## 3. Problèmes UX / Design

### Shop caché sans contrôle admin
La grille produits a `style="display:none"` hardcodé dans le HTML de la vitrine. Il n'y a aucun champ dans l'admin pour passer de "Coming Soon" à "Shop actif". Pour activer le shop lors du prochain drop, il faut éditer manuellement le HTML. Solution : ajouter un champ `shopVisible: true/false` dans `LSG_DATA` et dans l'admin, et conditionner le `display` dans `renderShopGrid()`.

### Countdown visible mais vide
Les 4 cellules `—` du countdown sont affichées en permanence même sans date. Ça ressemble à un bug pour un visiteur. Solution : cacher le bloc countdown quand `events.hero` est null, et n'afficher que "Date à confirmer" en texte simple.

### Recherche navigue instantanément
Dès 2 caractères, la search scroll vers une section. Si tu tapes "no rain no", tu te retrouves à sauter vers "Actus" dès que tu as tapé "no". Aucun debounce. Solution : ajouter un `setTimeout(fn, 300)` avec `clearTimeout` entre chaque keystroke.

### Admin : Supprimer sans confirmation
Un clic sur "Supprimer" sur une card artiste ou un produit le retire immédiatement. Pas de dialog de confirmation. Facile de supprimer quelque chose par accident. Solution : `confirm('Supprimer DONPESOOOS ?')` avant chaque suppression, ou un état "marqué pour suppression" avec annulation.

### Admin : Pas d'aperçu live
Tu édites des champs sans voir le résultat. Il faudrait idéalement un bouton "Voir la vitrine" ouvrant `http://localhost:8080/lsg_vitrine_mobile.html` dans un nouvel onglet, ou un iframe preview en side-panel.

### Admin : Workflow de sauvegarde en 4 étapes
Sauvegarder → aller dans Téléchargements → glisser-déposer → confirmer le remplacement. C'est 4 frictions pour une action qui devrait être 1. Le `fileHandle` (File System Access API) permet d'écrire directement au bon endroit si l'utilisateur "ouvre" le fichier via l'admin une première fois. Il faut guider explicitement l'utilisateur à charger le JSON via "📂 Charger JSON" lors de la première session, et ensuite tout sauvegarde est direct.

### Admin : Gradients CSS exposés aux non-devs
Le champ "Gradient fond" d'un artiste montre `linear-gradient(160deg,#0A0A0A 0%,#1A1A14 100%)`. Aucun membre du collectif non-technique ne peut utiliser ça. Solution : proposer un sélecteur de couleurs de départ/arrivée et générer le gradient automatiquement.

---

## 4. Problèmes Backend / Données

### Wiki ne surveille pas `lsg-data.json`
La tâche schedulée surveille uniquement `sources-brute/lsg_vitrine_mobile.html` via son hash md5. Mais la source de vérité opérationnelle est maintenant `lsg-data.json`. Si MAGIC700 modifie les artistes via l'admin et sauvegarde le JSON, le wiki ne le détectera jamais.

**Fix** : ajouter un deuxième hash dans `.vitrine-hash` pour `lsg-data.json`, ou créer un fichier `wiki/.data-hash` séparé, et étendre le script de synchro pour détecter les changements dans les deux fichiers.

### Pas de `lastModified` dans le JSON
Impossible de savoir quand le fichier a été édité en dernier sans regarder les métadonnées du fichier. Ajouter `"_lastModified": "2026-06-28T14:30:00"` mis à jour automatiquement à chaque sauvegarde admin.

### Pas de versioning des données
Un seul `lsg-data.json`. Si quelqu'un fait une erreur et sauvegarde, l'ancienne version est perdue. Solution : Git (le dossier est un repo git selon CLAUDE.md) — committer `lsg-data.json` à chaque sauvegarde. Ou garder des backups numérotés `lsg-data.2026-06-28.json`.

### `sources-brute/` vs `lsg_vitrine_mobile.html` à la racine
Il y a maintenant deux versions de la vitrine : `sources-brute/lsg_vitrine_mobile.html` (original, suivi par le wiki) et `haha/lsg_vitrine_mobile.html` (la version avec le fetch). Ce sont deux fichiers différents. Le wiki INGEST la version sources-brute qui n'a pas le système de fetch. La version à la racine (la vraie vitrine) n'est pas trackée par le wiki.

**Fix** : clarifier quelle version est "la" vitrine. Soit sources-brute devient la version avec fetch (et le wiki la suit), soit on crée un répertoire `dist/` pour la version production.

---

## 5. Revue de code (Senior)

### `Object.assign` vs deep merge
```js
Object.assign(LSG_DATA, json);
```
Shallow merge. Si `json` a des clés imbriquées (comme `events.timeline`), toute la sous-structure est remplacée, pas mergée. C'est le comportement voulu ici, mais c'est fragile si la structure évolue. Documenter explicitement.

### `JSON.parse(JSON.stringify(obj))` pour le deep clone
```js
SAVED_DATA = JSON.parse(JSON.stringify(DATA));
```
Ça marche mais c'est lent et perd les valeurs `undefined`. Utiliser `structuredClone(DATA)` (disponible depuis 2022 sur tous les navigateurs modernes).

### Inline `onclick` dans les template literals de `openProduct()`
```js
<button onclick="selectSize(this,'${s}')">
```
Si `s` contient un apostrophe (ex: taille `S'M`), la chaîne casse. Et `addToCart('${id}')` : si l'id contient des guillemets simples ou des backslash, ça plante. Utiliser des `data-*` attributes + le pattern data-action existant est plus solide.

### `products` est utilisé comme objet dans la vitrine, tableau dans le JSON
Deux formats pour la même donnée dans le même système. Toute évolution future (ajouter une clé, changer le schema) doit être faite en deux endroits avec une conversion entre les deux. Choisir un seul format.

### `selectSize()` ne stocke pas la taille sélectionnée
La fonction change visuellement le bouton sélectionné, mais ne stocke la valeur nulle part. Quand `addToCart()` est appelé, il ne sait pas quelle taille a été choisie. Avant l'intégration Stripe, il faudra un état `selectedSize` par produit.

### Pas de loading state pendant le fetch
La vitrine effectue un `fetch()` au démarrage. Si le réseau est lent, la page s'affiche avec les données inline, puis re-render avec le JSON. Cela peut créer un flash de contenu (les données inline s'affichent, puis les données JSON les remplacent). Solution : démarrer avec un spinner ou afficher les données inline directement (sans le fetch async au premier rendu).

---

## 6. Améliorations prioritaires (ordonnées par impact)

### P0 — Corriger maintenant
1. **Activer le fadeObserver après renderAll()** — les animations de scroll ne fonctionnent pas, c'est visible
2. **Décommenter le countdown** et le rendre conditionnel sur `events.hero`
3. **Ajouter la confirmation avant suppression** dans l'admin — risque de perte de données

### P1 — Avant le prochain drop
4. **Ajouter un toggle "Shop visible"** dans l'admin — sinon il faudra éditer le HTML à la main
5. **Ajouter le champ URL pour la discographie** dans l'admin
6. **Faire en sorte que le wiki suive lsg-data.json** en plus de la vitrine HTML
7. **Unifier le format products** (tout en tableau) dans la vitrine et le JSON

### P2 — Qualité de vie
8. **Debounce sur la search** (300ms)
9. **Remplacer le faux succès du formulaire partenaire** par un message honnête
10. **Cacher le bloc countdown** quand aucune date n'est définie
11. **Bouton "Voir la vitrine"** dans l'admin
12. **Timestamp `_lastModified`** dans lsg-data.json à chaque save

### P3 — Vision long terme
13. **Hébergement** : mettre la vitrine sur Vercel/Netlify (gratuit), avec `lsg-data.json` en repo Git → chaque commit déclenche un redéploiement
14. **Sélecteur couleur** pour les gradients artistes dans l'admin
15. **Historique des versions** via Git ou backups automatiques du JSON
16. **Images réelles** : WebP, lazy loading, CDN (quand les photos sont disponibles)

---

*Audit produit par Claude — 2026-06-28*
