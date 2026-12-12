# Mesures de risque — Projet de groupe · Variante V4 (backtesting 2019)

**INSEA — 2e année Actuariat et Finance · Cours de M. Mohammed Mraoua · 2026–2027**

Amine Fidah · Samir Lhawa · Mouad Mechdali · Taha Rachidi El Bachir

---

## Objet

Le projet place le groupe dans le rôle de l'équipe risques d'une institution financière, qui doit présenter au comité des risques :

- le **capital nécessaire à un an** ;
- la **fiabilité** de ce chiffre ;
- l'**effet de la diversification** ;
- la **répartition du capital** entre les activités.

Horizon d'un an, montants en MDH, perte comptée positivement. L'institution est fictive, les données de marché sont réelles.

## Cas étudié : V4 — Caisse de retraite Amane

| Bloc | Paramètres |
|---|---|
| Actions MASI | 300 MDH |
| Actions zone euro | 200 MDH investis dans l'indice CAC 40. Perte en MAD : $`200\,\bigl(1-(1+R_{CAC})(1+R_{EUR/MAD})\bigr)`$ |
| Obligations longues | 700 MDH, duration 10 |

**Année de backtesting du groupe : 2019.** Les estimations utilisent les 500 séances communes précédant le 31/12/2018 (aucune donnée de 2019).

### Modèle (règles communes de l'énoncé)

- **Actions :** perte $`V(1-e^{r})`$, avec $`r`$ normal de moyenne 6 % ; volatilité annuelle = volatilité journalière $`\times\sqrt{250}`$.
- **Poche européenne :** rendement en dirhams $`r_C+r_F`$ (CAC 40 + change), couple $`(r_C,r_F)`$ supposé binormal.
- **Obligations :** perte $`V\times D\times\Delta y`$, avec $`\Delta y\sim\mathcal N(0;1\%^2)`$, soit $`L_3\sim\mathcal N(0,70^2)`$.
- **Dépendance :** taus de Kendall estimés sur rendements hebdomadaires entre les deux poches actions ; 0,2 entre actions et obligations ; $`\rho=\sin(\pi\tau/2)`$. Simulation de $`r=F^{-1}(1-U)`$ pour que les pertes soient positivement dépendantes.

### Données

- MASI (fichier fourni), CAC 40 et EUR/MAD en cours de clôture quotidiens, 2014–2019.
- Les trois séries sont **alignées par jointure interne** sur les dates communes, puis converties en rendements logarithmiques journaliers et hebdomadaires (`returns_daily.csv`, `returns_weekly.csv`).
- Les exports utilisés proviennent d'Investing.com. L'énoncé indique Yahoo Finance (^FCHI) pour le CAC 40 et Bank Al-Maghrib pour l'EUR/MAD.

## Travail demandé

### Étape 1 — Mesurer
Modéliser la perte à un an de chaque bloc et calculer $`\mathrm{VaR}_{99,5\%}`$ et $`\mathrm{ES}_{99\%}`$, en forme fermée quand c'est possible, sinon par simulation ($`10^6`$ tirages, graine fixée). Commenter le rapport ES/VaR.

### Étape 2 — Estimer
Sur le bloc de marché (poche actions, données journalières) : estimer $`\mathrm{VaR}_{99\%}`$ et $`\mathrm{ES}_{97,5\%}`$ à un jour par trois méthodes (empirique, normale ajustée, valeurs extrêmes POT) ; intervalle de confiance bootstrap à 95 % pour l'estimateur empirique ; passage de la volatilité journalière à la volatilité annuelle et limite de cette conversion.

### Étape 3 — Tester
Sur 2019, fenêtre glissante de 500 jours : exceptions de la VaR à 99 %, test de Kupiec, statistique $`Z_2`$ pour l'ES à 97,5 %, score pinball moyen, recommandation d'une méthode.

### Étape 4 — Agréger
Agréger les blocs à un an avec une copule gaussienne puis une copule de Student à 4 degrés de liberté ; calculer l'ES à 99 % du total et le bénéfice de diversification pour chaque copule.

### Étape 5 — Allouer et recommander
Allocation d'Euler de l'ES à 99 % par bloc (copule de Student), comparée à l'allocation proportionnelle ; trois recommandations chiffrées au comité, chacune avec sa principale limite.

### Question spécifique (V4)
Décomposer le risque de la poche européenne entre **risque actions** et **risque de change**. La baisse de l'euro amortit-elle ou amplifie-t-elle les pertes sur le CAC 40 ?

## Principaux résultats

| | Résultat |
|---|---|
| ES 99 % isolées (MASI / Europe / Obligations) | 57,4 / 47,1 / 186,6 MDH (somme 291 MDH) |
| VaR 99 % à un jour, poche actions (3 méthodes) | 5,80 à 6,17 MDH ; IC bootstrap [5,16 ; 7,00] |
| Backtesting 2019 | 4 exceptions sur 242 jours pour chaque méthode (Kupiec $`p=0{,}35`$) ; aucune ES rejetée ; meilleur score pinball : POT |
| **ES 99 % du total** | **220,1 MDH** (gaussienne) · **235,4 MDH** (Student, retenu) |
| Bénéfice de diversification | 71,3 MDH (gaussienne) · 55,6 MDH, soit 19 % (Student) |
| Allocation d'Euler (Student) | Obligations 169,5 MDH (72 %) · MASI 37,4 · Europe 28,5 |
| Question spécifique | 96 % risque actions, 4 % change ; corrélation CAC–EUR/MAD $`-0{,}112`$ ($`p=0{,}012`$) : le change **amortit** légèrement les pertes, sans être une couverture |

## Organisation du dépôt

```
Align.py                    Alignement des séries et calcul des rendements (Python)
Data/                       Cours MASI, CAC 40, EUR/MAD (Investing.com) et rendements alignés
R/
  Mesuer.R                  Étape 1 — VaR et ES à un an par bloc
  Estimer.R                 Étape 2 — empirique, normale, POT
  BootstrappingInterval.R   Étape 2 — intervalle de confiance bootstrap
  Agreger.R                 Étapes 4 et 5 — copules, diversification, allocation
  Effet de change.R         Question spécifique — décomposition actions / change
Docs/
  rapport_V4_Caisse_Amane.pdf      Rapport complet : théorie, résultats et graphiques ; code R en annexe
  projet_V4_Caisse_Amane-8.pdf     Rapport complet, version avec le code et ses sorties dans le texte
  presentation_V4_Amane_42.pdf     Présentation au comité des risques
  euler_vs_proportionnelle.pdf     Démonstration : allocation d'Euler et allocation proportionnelle
  bonus_agreger_change.pdf         Démonstration : agrégation et effet de change
Latex/
  projet_V4_overleaf.zip    Sources LaTeX
  couverture_rapport.tex    Page de couverture de projet_V4_Caisse_Amane-8.pdf
  rapport/                  Sources LaTeX de rapport_V4_Caisse_Amane.pdf (tex et figures)
```

Le code du backtesting (étape 3) figure dans l'annexe A.4 de `rapport_V4_Caisse_Amane.pdf`.

## Reproduire les résultats

1. Ouvrir R à la racine du dépôt (les scripts lisent `Data/returns_daily.csv` et `Data/returns_weekly.csv`).
2. Exécuter les scripts dans l'ordre, dans la même session R (chacun réutilise des objets créés par les précédents) : `R/Mesuer.R`, `R/Estimer.R`, `R/BootstrappingInterval.R`, `R/Agreger.R`, `R/Effet de change.R`.
3. Étape 3 : exécuter le code de l'annexe A.4 de `rapport_V4_Caisse_Amane.pdf`.
4. Packages : base R et `MASS` (ajustement de la loi de Student).
5. Graines : 777 (bootstrap et copules, $`10^6`$ scénarios) ; 42 (Monte Carlo du backtesting de l'ES, étape 3).

## Références

- A. J. McNeil, R. Frey, P. Embrechts, *Quantitative Risk Management: Concepts, Techniques and Tools*, éd. révisée, Princeton University Press, 2015.
- D. Ruppert, D. S. Matteson, *Statistics and Data Analysis for Financial Engineering, with R examples*, 2e éd., Springer, 2015, ch. 8 (copules).
- M. Mraoua, *Mesures de risque*, supports de cours, séances 1 à 3, INSEA, 2026–2027.

## Usage de l'IA

Des assistants d'IA générative (Claude, Anthropic ; ChatGPT, OpenAI) ont servi à relire et commenter le code, reformuler des explications théoriques et mettre en forme les documents LaTeX. Les choix de modélisation, l'exécution des scripts et l'interprétation des résultats relèvent du groupe.
