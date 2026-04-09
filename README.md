# Planner UV

Application Flutter mobile pour **simuler, optimiser et planifier** l’utilisation d’un solde de monnaie virtuelle **UV** afin de **maximiser une commission fixe par palier**, sur une période donnée.

---

# 1. Vision produit

## Objectif
Permettre à un utilisateur de saisir son solde UV actuel, son horizon de temps restant, et d’obtenir automatiquement **la meilleure stratégie d’allocation** possible selon un barème de commissions fixes.

## Ce que fait l’application
- simule des plans d’utilisation du solde ;
- calcule la commission totale estimée ;
- optimise la répartition sur plusieurs transactions et/ou plusieurs jours ;
- compare plusieurs scénarios ;
- explique le plan retenu ;
- conserve l’historique des simulations.

## Ce que l’application ne fait pas
- n’exécute aucune transaction ;
- ne déclenche aucun paiement ;
- ne remplace pas un système financier réel ;
- ne traite jamais la commission comme un pourcentage.

---

# 2. Règle métier centrale

## Principe
Chaque transaction, ou chaque total journalier selon le mode configuré, tombe dans **un palier** qui donne une **commission fixe**.

## Règle absolue
La commission est **fixe par tranche**.  
Elle ne doit **jamais** être calculée en pourcentage.

## Objectif d’optimisation
Pour un solde donné et un nombre de jours restants donné, le moteur doit chercher la stratégie qui :

1. maximise la commission totale ;
2. en cas d’égalité, utilise au mieux le solde disponible ;
3. en cas d’égalité persistante, choisit le plan le plus simple, stable et lisible ;
4. affiche clairement les transactions, les jours, le total de commission et le reste.

---

# 3. Ambiguïtés métier à signaler avant implémentation finale

Ces points doivent être validés tôt pour éviter une mauvaise interprétation du calcul :

## A. Nature exacte du “stock” UV
Le solde est-il :
- consommé une seule fois sur la période ;
- rechargé chaque jour ;
- ou réutilisable selon une mécanique métier non décrite ?

### Règle confirmée
Le solde saisi représente **le solde UV restant à consommer sur les jours restants du mois courant**.

Exemple :
- si l’utilisateur a `500 000` UV ;
- et qu’il reste encore des jours dans le mois ;
- alors ces `500 000` UV constituent le budget total à répartir sur cette fin de mois.

## B. Sens de “commission journalière”
Le tableau mentionne “commission journalière”.

### Règle confirmée
La commission est calculée sur **le total cumulé du jour** selon le palier atteint par ce total journalier.

Cela signifie que :
- plusieurs opérations peuvent exister dans une même journée ;
- mais le calcul métier de la commission se fait sur **la somme cumulée du jour** ;
- la commission journalière correspond donc au palier du **total quotidien**, pas à chaque transaction individuelle.

### Décision de conception
Le moteur doit être conçu de façon modulaire pour permettre deux stratégies :
- `perDayTotal` → **mode confirmé par défaut**
- `perTransaction` → mode extensible futur si la règle métier change

Pour cette application, le moteur d’optimisation et l’interface doivent être pensés d’abord autour de `perDayTotal`.

## C. Transactions illimitées ou plafonnées
Le métier mentionne une **limite quotidienne optionnelle**.  
Il faut confirmer :
- si l’absence de limite signifie “illimité” ;
- et si une transaction minimale > 0 est toujours autorisée.

### Hypothèse de départ
Sans limite fournie, le moteur considère qu’il n’y a **pas de plafond artificiel**, tout en restant borné par le solde et l’horizon.

## D. Gestion des décimales
Les montants fournis sont en FCFA et ressemblent à des entiers.

### Hypothèse de départ
Tous les montants sont traités en **entiers** pour garantir précision, simplicité et performance.

---

# 4. Barème officiel des paliers

Le système doit embarquer ce tableau comme configuration initiale modifiable par l’utilisateur.

| Borne basse | Borne haute | Commission |
|---|---:|---:|
| 1 | 9 995 | 50 |
| 10 000 | 99 995 | 225 |
| 100 000 | 174 995 | 650 |
| 175 000 | 249 995 | 1 075 |
| 250 000 | 599 995 | 1 450 |
| 600 000 | 999 995 | 2 250 |
| 1 000 000 | 1 499 995 | 3 300 |
| 1 500 000 | 1 999 995 | 3 820 |
| 2 000 000 | 2 999 995 | 4 340 |
| 3 000 000 | 3 999 995 | 5 200 |
| 4 000 000 | 4 999 995 | 6 060 |
| 5 000 000 | 5 999 995 | 6 920 |
| 6 000 000 | 6 999 995 | 7 780 |
| 7 000 000 | 7 999 995 | 8 640 |
| 8 000 000 | 8 999 995 | 9 500 |
| 9 000 000 | 9 999 995 | 10 350 |
| 10 000 000 | 12 499 995 | 11 500 |
| 12 500 000 | 14 999 995 | 14 250 |
| 15 000 000 | 17 499 995 | 17 000 |
| 17 500 000 | 19 999 995 | 19 750 |
| 20 000 000 | illimité | 22 500 |

---

# 5. Proposition de conception produit

## Positionnement
Une application utilitaire spécialisée, sobre, fiable et rapide, pensée pour un usage réel mobile.

## Priorités produit
- performance perçue très élevée ;
- calcul fiable et reproductible ;
- simplicité de lecture du résultat ;
- architecture facilement extensible ;
- expérience fluide “type messagerie moderne” dans la réactivité.

## Principes UX
- un écran = une intention claire ;
- saisie rapide ;
- résultat visible immédiatement ;
- peu de friction ;
- hiérarchie visuelle nette ;
- pas de surcharge technique pour l’utilisateur final.

---

# 6. Architecture technique proposée

## Choix global
Une architecture **feature-first + couches séparées**, simple mais propre :

- `presentation`
- `domain`
- `data`
- `core`

Cela donne une base maintenable sans surcomplexifier un projet Flutter de départ.

## Structure cible

```/dev/null/planner_readme_structure.txt#L1-39
lib/
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart

  core/
    errors/
    utils/
    constants/
    extensions/

  features/
    simulation/
      presentation/
        pages/
        widgets/
        providers/
      domain/
        entities/
        usecases/
        services/
        repositories/
      data/
        models/
        datasources/
        repositories/

    tiers/
      presentation/
      domain/
      data/

    history/
      presentation/
      domain/
      data/

    settings/
      presentation/
      domain/
      data/

  shared/
    widgets/
    models/
    formatters/
    validators/
```

## Pourquoi cette structure
- séparation claire UI / logique / stockage ;
- moteur de calcul indépendant des widgets ;
- testabilité élevée ;
- possibilité d’ajouter facilement de nouveaux modes de calcul ;
- évolutivité si l’application grossit.

---

# 7. State management

## Choix recommandé
**Riverpod**

## Pourquoi
- moderne et très adapté à Flutter ;
- excellente séparation des dépendances ;
- testable ;
- limite bien la logique dans les widgets ;
- très bon contrôle de la réactivité ;
- simple à garder fluide.

## Règle
La logique métier et les calculs restent hors UI.  
Les widgets ne font que :
- lire l’état ;
- déclencher des actions ;
- afficher les données.

---

# 8. Persistance locale

## Choix recommandé
**Isar** pour les données structurées locales.

## Pourquoi
- très bon pour mobile ;
- rapide ;
- pratique pour historique et paramètres ;
- adapté à des listes d’objets ;
- plus cohérent qu’un simple stockage clé-valeur si l’app garde un vrai historique.

## Répartition
- `tiers` : base locale modifiable ;
- `history` : simulations passées ;
- `settings` : préférences utilisateur ;
- `lastSimulationInput` : dernier formulaire saisi.

## Import / export
Le tableau des paliers pourra être :
- exporté en JSON ;
- importé depuis JSON ;
- validé avant sauvegarde.

---

# 9. Modélisation des données

## `Tier`
Représente un palier.

Champs recommandés :
- `id`
- `minAmount`
- `maxAmount` nullable si illimité
- `fixedCommission`
- `sortOrder`
- `isActive`

## `SimulationInput`
Entrée du moteur.

Champs :
- `balance`
- `remainingDays`
- `maxTransactionsPerDay` nullable
- `calculationMode`
- `currencyLabel`
- `tiersSnapshot`
- `createdAt`

## `TransactionPlan`
Une transaction individuelle recommandée.

Champs :
- `amount`
- `commission`
- `dayIndex`
- `tierId`
- `reason`

## `DailyAllocation`
Allocation d’une journée.

Champs :
- `dayIndex`
- `transactions`
- `totalAmountUsed`
- `totalCommission`
- `unusedCapacityNote`

## `SimulationResult`
Sortie complète du moteur.

Champs :
- `totalCommission`
- `usedBalance`
- `remainingBalance`
- `recommendedTransactionCount`
- `dailyAllocations`
- `explanation`
- `optimizationSummary`
- `strategyLabel`

## `HistoryItem`
Historique d’une simulation.

Champs :
- `id`
- `input`
- `result`
- `createdAt`
- `title`
- `notes` nullable

## `Settings`
Préférences globales.

Champs :
- `calculationMode`
- `currencyLabel`
- `numberFormat`
- `themeMode`
- `useCompactCards`
- `defaultRemainingDays`
- `defaultMaxTransactionsPerDay` nullable

---

# 10. Algorithme d’optimisation proposé

## Objectif
Trouver le meilleur plan selon :
- commission maximale ;
- meilleure utilisation du solde ;
- meilleure lisibilité.

## Approche recommandée
Un moteur basé sur :
1. **prétraitement des paliers** ;
2. **génération des options pertinentes** ;
3. **programmation dynamique / optimisation discrète** ;
4. **reconstruction du plan optimal**.

## Pourquoi la programmation dynamique
Le problème ressemble à un mélange de :
- choix discrets par paliers ;
- contrainte de budget ;
- contrainte temporelle ;
- contrainte éventuelle de nombre de transactions.

Une approche gloutonne pure serait risquée, car :
- le meilleur ratio local ne donne pas toujours le meilleur total global ;
- plusieurs jours peuvent changer l’optimum ;
- certaines combinaisons dominent d’autres seulement à long terme.

## Idée de modélisation
Comme la commission est calculée sur **le total cumulé de chaque journée**, le moteur doit surtout raisonner en **allocations journalières**.

Le moteur peut travailler sur des **montants journaliers candidats utiles**, en priorité :
- bornes basses de chaque palier ;
- bornes hautes de chaque palier ;
- quelques montants représentatifs dominants si nécessaire.

Ensuite :
- il répartit le solde global restant sur les jours restants du mois ;
- il évalue les transitions d’état jour par jour ;
- il conserve le meilleur résultat pour un budget et un nombre de jours donnés ;
- il reconstruit la meilleure séquence d’allocations journalières.

## Score de comparaison
Le comparateur entre deux plans suit cet ordre :
1. commission totale la plus élevée ;
2. solde utilisé le plus élevé ;
3. nombre de transactions plus simple si possible ;
4. distribution plus stable et lisible.

## Cas à gérer
- solde nul ;
- solde inférieur au plus petit palier ;
- un seul jour restant ;
- beaucoup de jours ;
- plafond quotidien de transactions ;
- égalité entre plusieurs stratégies ;
- reste de solde non exploitable.

## Résultat attendu
Le moteur renvoie :
- le meilleur score ;
- le détail jour par jour ;
- pour chaque jour, le total alloué et le palier atteint ;
- éventuellement le détail transactionnel si l’utilisateur veut ventiler une journée ;
- le reliquat ;
- une explication textuelle simple.

---

# 11. Écrans à prévoir

## 1. Accueil
Contenu :
- résumé du dernier solde ;
- accès rapide à la simulation ;
- aperçu du dernier résultat ;
- navigation vers historique, paliers, réglages.

## 2. Simulation
Contenu :
- champ `solde actuel`;
- champ `jours restants`;
- champ optionnel `transactions max / jour`;
- sélecteur de mode ;
- bouton `Optimiser`.

Comportement :
- validation immédiate ;
- messages clairs ;
- accès rapide au résultat.

## 3. Résultat
Contenu :
- commission totale estimée ;
- stratégie optimale ;
- nombre de transactions ;
- montants recommandés ;
- répartition par jour ;
- reliquat ;
- explication ;
- action copier / partager.

## 4. Paliers
Contenu :
- liste triée ;
- ajout / édition / suppression ;
- import / export JSON ;
- validation anti-chevauchement ;
- détection des incohérences.

## 5. Historique
Contenu :
- liste des simulations ;
- date / heure ;
- solde ;
- commission obtenue ;
- accès au détail ;
- rechargement d’un scénario.

## 6. Paramètres
Contenu :
- mode de calcul ;
- unité affichée ;
- préférences d’interface ;
- options de format des nombres.

---

# 12. Direction UI / Design system

## Style visuel
Exclusivement :
- noir ;
- blanc ;
- gris.

## Identité
- minimaliste ;
- professionnelle ;
- propre ;
- sobre ;
- lisible.

## Principes UI
- cartes monochromes simples ;
- bordures fines ;
- grands espacements ;
- typographie forte pour les chiffres ;
- contraste utilisé pour la hiérarchie ;
- pas d’effets décoratifs inutiles.

## Composants clés
- `PrimaryButton`
- `InputCard`
- `MetricCard`
- `SectionHeader`
- `ResultSummaryCard`
- `DailyPlanCard`
- `EmptyStateView`

## Sensation attendue
Une interface très réactive, sans lourdeur visuelle, avec transitions discrètes et fluides.

---

# 13. Performance et fluidité

## Objectif
Donner une impression de fluidité comparable à une app très optimisée.

## Règles
- éviter les rebuilds inutiles ;
- découper les widgets ;
- mémoïser les calculs utiles ;
- isoler le moteur de calcul ;
- garder les animations très légères ;
- utiliser listes performantes ;
- éviter tout traitement lourd dans l’UI thread si le calcul devient volumineux.

## Si besoin plus tard
Le moteur pourra être déplacé dans un `isolate` pour les calculs plus lourds.

---

# 14. Validation et robustesse

## Entrées utilisateur
Valider :
- solde obligatoire ;
- entier positif ;
- jours restants > 0 ;
- limite quotidienne positive si renseignée.

## Paliers
Valider :
- borne basse >= 1 ;
- borne haute > borne basse ;
- commission > 0 ;
- aucun chevauchement ;
- ordre cohérent ;
- continuité ou trous explicitement assumés.

## Résilience
L’application doit :
- refuser poliment les données incohérentes ;
- afficher des messages clairs ;
- ne jamais crasher sur une mauvaise saisie.

---

# 15. Historique et traçabilité

## Historique minimum
Chaque simulation sauvegarde :
- date ;
- input ;
- mode de calcul ;
- résultat ;
- stratégie retenue.

## Fonctions utiles
- recharger un ancien scénario ;
- dupliquer un scénario pour le modifier ;
- comparer deux simulations ;
- conserver un snapshot du barème utilisé lors du calcul.

Cela évite qu’un ancien résultat change si les paliers ont été modifiés après coup.

---

# 16. Plan de développement recommandé

## Phase 1 — Cadrage métier
- valider les ambiguïtés ;
- figer les hypothèses initiales ;
- formaliser les règles de comparaison des plans.

## Phase 2 — Domaine
- créer les entités ;
- créer les validateurs ;
- créer les use cases ;
- écrire le moteur d’optimisation.

## Phase 3 — Tests du moteur
- tests unitaires ;
- cas limites ;
- reconstruction du plan ;
- validations de paliers.

## Phase 4 — Data
- persistance locale ;
- repositories ;
- import/export JSON ;
- historique.

## Phase 5 — UI
- thème monochrome ;
- navigation ;
- écrans principaux ;
- composants réutilisables.

## Phase 6 — Finitions
- messages d’erreur ;
- empty states ;
- partage / copie ;
- optimisation des performances.

---

# 17. Stratégie de tests

## Tests unitaires
À couvrir en priorité :
- validation des paliers ;
- recherche du palier correspondant ;
- calcul de commission ;
- comparaison entre deux plans ;
- reconstruction du plan optimal ;
- petits soldes ;
- gros soldes ;
- cas sans solution ;
- cas d’égalité.

## Tests d’intégration
- simulation complète avec persistance ;
- sauvegarde / rechargement historique ;
- import / export JSON.

## Tests widget
- validation formulaire ;
- affichage du résultat ;
- rendu des cartes principales ;
- navigation entre écrans.

---

# 18. Hypothèses initiales proposées pour démarrer le code

Si rien n’est précisé avant implémentation, voici les hypothèses de départ les plus sûres :

1. les montants sont des entiers ;
2. le solde saisi est le budget total restant à consommer sur les jours restants du mois courant ;
3. le mode par défaut est `perDayTotal` ;
4. l’utilisateur peut laisser la limite quotidienne vide pour signifier “pas de limite explicite” ;
5. les anciens calculs conservent une copie locale du barème utilisé ;
6. toute optimisation suit strictement le barème officiel ;
7. en cas d’égalité, on préfère le plan le plus simple à exécuter.

---

# 19. Livrables de code visés ensuite

Après ce cadrage, les livrables techniques seront :

1. structure Flutter propre ;
2. thème monochrome minimaliste ;
3. entités et modèles ;
4. moteur d’optimisation indépendant ;
5. Riverpod pour l’état ;
6. persistance locale Isar ;
7. écrans complets ;
8. import/export JSON ;
9. historique ;
10. suite de tests.

---

# 20. Résumé

Ce projet doit être conçu comme un **outil d’aide à la décision**, pas comme une simple calculatrice.  
La qualité principale attendue est :

- **fiabilité du moteur**
- **clarté du résultat**
- **architecture propre**
- **interface très fluide**
- **style noir et blanc minimaliste**

La priorité absolue est de construire un moteur métier robuste, testable et extensible, puis de l’exposer dans une application Flutter professionnelle, rapide et agréable à utiliser.