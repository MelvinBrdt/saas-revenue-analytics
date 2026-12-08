# SaaS Revenue Analytics

[![dbt CI](https://github.com/MelvinBrdt/saas-revenue-analytics/actions/workflows/dbt-ci.yml/badge.svg)](https://github.com/MelvinBrdt/saas-revenue-analytics/actions/workflows/dbt-ci.yml)

**Le chiffre d’affaires progresse. Mais les revenus récurrents suivent-ils le budget ? Et quelles factures restent à encaisser ?**

Ce projet personnel explore ces questions à travers le cas d’un éditeur de logiciels par abonnement. Il transforme des données de clients, d’abonnements et de facturation en un rapport financier commenté, conçu pour aider à comprendre les résultats et à identifier les points à examiner.

👉 **[Consulter le rapport interactif](https://melvinbrdt.github.io/saas-revenue-analytics/)**

Derrière le rapport, ce dépôt présente toute la chaîne de traitement, de la préparation des données à la publication automatisée, en passant par le calcul des indicateurs et les tests de cohérence. Les choix de calcul sont documentés pour permettre de comprendre comment les résultats sont obtenus.

Je suis data engineer. Mon expérience dans la conception de flux de données et de rapports Power BI, ainsi que mes échanges avec les métiers, notamment le contrôle de gestion, ont guidé cette démarche. Je pars des questions métier pour construire des indicateurs utiles et vérifiables.

Ce projet est aussi un terrain d’apprentissage. J’y explore de nouveaux outils, approfondis ma pratique et continue de mettre en œuvre les compétences acquises au fil de mes expériences.

*Les données sont entièrement fictives. J’y ai volontairement intégré des factures annulées, des retards de paiement et des statuts mal formatés pour mettre les calculs à l’épreuve de situations que l’on peut rencontrer en entreprise. Le périmètre et ses limites sont détaillés plus bas.*

## Ce que le rapport permet de comprendre

Le rapport met en regard la facturation, les revenus récurrents et les paiements. Il distingue les constats tirés des données des hypothèses qu’il faudrait vérifier auprès des équipes. Un lexique accompagne la lecture pour expliquer les termes financiers.

Sur la période de janvier à juin 2026, trois exemples illustrent cette démarche :

- **Un budget global atteint peut masquer un écart sur les abonnements.** Le montant facturé atteint 100,6 % du budget sur la période. Pourtant, le revenu mensuel récurrent, ou MRR, reste 105 € sous son objectif en avril et en mai. En mai, le montant facturé dépasse même son budget de 45 €. Les deux indicateurs racontent des aspects différents de l’activité.
- **Un revenu stable peut masquer la perte d’un client.** En avril, l’arrivée d’un nouveau client compense exactement le départ d’un autre, qui représentait 21 % du MRR à l’ouverture du mois. Le total reste stable, mais la composition du portefeuille change.
- **Un délai moyen rassurant peut masquer des retards.** Les factures réglées l’ont été en 27 jours en moyenne, pour une échéance à 30 jours. Pourtant, 8 sur 25 ont été payées en retard, et une autre facture reste impayée 61 jours après son échéance.

## Les compétences mises en pratique

Chaque étape peut être examinée dans le dépôt, depuis la définition d’un indicateur jusqu’à sa présentation dans le rapport.

| Compétence | Mise en pratique dans le projet | Où le vérifier |
|---|---|---|
| Traduire une question métier en indicateur | Définir ce que l’on mesure, à quelle date et selon quelles règles | [Lexique du rapport](https://melvinbrdt.github.io/saas-revenue-analytics/#lexique), [définitions des modèles](models/marts/finance/finance.yml) |
| Structurer les données pour l’analyse | Séparer le nettoyage, les calculs intermédiaires et les tables destinées au reporting | [Modèles SQL](models/) |
| Vérifier les résultats | Contrôler les données, rapprocher les totaux et comparer les calculs à des résultats attendus écrits à la main | [Tests SQL](tests/), [tests unitaires](models/marts/finance/finance.yml) |
| Automatiser les contrôles et la publication | Reconstruire et tester le projet à chaque proposition de modification, puis publier le rapport après une mise à jour de `main` validée par la CI | [Workflow GitHub Actions](.github/workflows/dbt-ci.yml) |
| Expliquer les chiffres | Relier les indicateurs aux questions métier, commenter les résultats et expliciter les limites d’interprétation | [Source du rapport](reports/index.qmd) |
| Faciliter la lecture et la maintenance du code | Appliquer des conventions SQL et documenter le rôle des modèles | [Configuration SQLFluff](.sqlfluff), [modèles](models/) |

## Les situations prévues dans les données

Le jeu de données contient **6 clients, 7 abonnements et 32 factures sur six mois**. Un [script Python](scripts/generate_data.py) permet de le reproduire. Son volume réduit permet de retrouver les cas dans les fichiers et de vérifier les résultats à la main.

Plusieurs situations ont été ajoutées volontairement pour vérifier des règles que des données trop simples ne permettraient pas d’éprouver.

| Situation incluse | Ce qu’elle permet de vérifier |
|---|---|
| Plusieurs factures pour un client sur un même mois | Additionner toutes les factures sans supposer qu’un client n’en reçoit qu’une |
| Deux abonnements pour un même client | Distinguer le nombre d’abonnements du nombre de clients et agréger leur revenu récurrent |
| Une facture annulée, parfois seule facture du client sur le mois | Exclure son montant tout en conservant la trace de l’annulation et le mois concerné |
| Une facture émise après la résiliation d’un abonnement | Conserver la facturation même lorsque l’abonnement n’est plus actif |
| Une facture datée du dernier jour du mois | Inclure correctement les bornes de la période analysée |
| Des factures payées en retard et d’autres encore impayées | Distinguer le délai observé sur les paiements reçus du retard des factures à encaisser |
| Un statut brut écrit ` OPEN` | Nettoyer les espaces et la casse avant d’appliquer les règles de calcul |

Tous les scénarios ne figurent pas dans le rapport. La baisse de revenu d’un client qui reste actif (*contraction*) et le retour d’un ancien client (*réactivation*) sont notamment couverts par des jeux de données spécifiques dans les tests unitaires.

## Des indicateurs dont le sens est explicite

Un montant facturé, un revenu récurrent et un paiement reçu répondent à des questions différentes. Le projet précise donc le périmètre de chaque mesure.

| Mesure | Définition retenue |
|---|---|
| **Montant facturé** | Somme des factures payées ou en attente de paiement, hors factures annulées |
| **Revenu mensuel récurrent (MRR)** | Somme des prix mensuels des abonnements actifs le dernier jour du mois |
| **Perte de clients (churn)** | Passage à zéro du MRR d’un client. Perdre un abonnement tout en en conservant un autre relève d’une contraction |
| **Retard de paiement** | Nombre de jours depuis l’échéance d’une facture encore impayée à la date d’arrêt du rapport |
| **Écart au budget** | Réalisé moins budget, calculé séparément pour le montant facturé et le MRR |

Le rapport suit les factures à encaisser et les délais de paiement. Il ne présente pas de suivi des encaissements par période ni de calcul du revenu rattaché à sa période comptable. Le « chiffre d’affaires facturé » désigne ici le montant des factures non annulées.

Les autres indicateurs, notamment la rétention des revenus et le DSO, qui exprime l’encours client en jours de facturation, sont expliqués dans le [lexique du rapport](https://melvinbrdt.github.io/saas-revenue-analytics/#lexique).

## Comment le projet fonctionne

### Les outils et leur rôle

| Outil | Rôle dans le projet |
|---|---|
| Python | Générer les données et les charger dans la base |
| DuckDB | Stocker et interroger les données dans une base locale, sans serveur |
| SQL et dbt | Transformer les données, centraliser les règles de calcul, tester et documenter les modèles |
| SQLFluff | Vérifier le respect des conventions d’écriture SQL |
| Quarto et Plotly | Produire le rapport commenté et ses graphiques interactifs |
| GitHub Actions et GitHub Pages | Exécuter les contrôles automatiquement et publier le rapport en ligne |

### Le parcours des données

Les fichiers CSV reprennent la structure d’exports d’un outil de gestion de la relation client (CRM) et d’un outil de facturation. Python les charge dans DuckDB. Les modèles dbt les transforment ensuite en tables destinées à l’analyse, que le rapport consulte pour présenter les résultats.

```mermaid
flowchart LR
    A[Fichiers CSV<br>Clients, abonnements, factures] --> B[Chargement Python<br>Base DuckDB]
    B --> C[Modèles dbt<br>Nettoyage et calculs SQL]
    D[Budget mensuel<br>CSV versionné] --> C
    C --> E[Tables financières<br>Indicateurs testés]
    E --> F[Rapport interactif<br>Quarto et Plotly]
```

<details>
<summary>Voir l’organisation des modèles</summary>

Les transformations sont réparties en couches pour donner à chaque modèle un rôle précis. Un *mart* est ici une table préparée pour répondre à un besoin d’analyse.

| Couche | Modèles | Rôle |
|---|---|---|
| Référence | `budget_monthly` | Fournir le budget mensuel, saisi dans un CSV et versionné dans le dépôt |
| Staging | `stg_crm__customers`, `stg_billing__subscriptions`, `stg_billing__invoices` | Nettoyer et typer les données brutes |
| Intermédiaire | `int_months`, `int_subscription_monthly_mrr`, `int_customer_monthly_mrr` | Construire le calendrier et calculer le MRR de fin de mois par abonnement, puis par client |
| Table de faits | `fct_invoices` | Rattacher les factures aux clients et calculer le montant facturé, avec une ligne par facture |
| Dimension | `dim_customers` | Fournir les informations descriptives des clients |
| Marts de facturation | `mart_monthly_billing`, `mart_customer_monthly_billing` | Agréger la facturation par mois et par client |
| Marts de revenu récurrent | `mart_customer_monthly_mrr`, `mart_monthly_mrr`, `mart_monthly_mrr_by_plan` | Analyser les mouvements de MRR par client, les totaux mensuels et leur répartition par offre |
| Marts de paiement | `mart_open_invoices`, `mart_customer_payment_behavior` | Suivre les factures à encaisser et les délais de paiement observés |
| Marts de synthèse | `mart_budget_vs_actual`, `mart_finance_kpis` | Comparer les résultats au budget et rassembler les indicateurs à la date d’arrêt |
| Rapport | `reports/index.qmd` | Mettre en forme et commenter les résultats issus des modèles |

La documentation dbt permet de parcourir les définitions et le graphe détaillé des dépendances. Les commandes pour la consulter figurent plus bas.

</details>

### Les choix qui déterminent les résultats

- **Conserver les factures pour préserver la traçabilité.** Une facture annulée reste dans la table de faits, avec une contribution nulle au montant facturé. Une facture émise après une résiliation reste comptée. Si son abonnement est inconnu, une jointure SQL conserve la facture et un test signale l’anomalie.
- **Calculer le MRR à partir des abonnements.** Une facture peut être ponctuelle ou annulée. Le revenu récurrent repose donc sur les abonnements actifs à la fin du mois. Par convention, un abonnement dont la date de fin tombe le dernier jour du mois est déjà exclu de ce MRR.
- **Suivre les mouvements au niveau du client.** Une perte partielle de revenu, un départ complet et le retour d’un client sont distingués pour expliquer ce qui fait varier le total.
- **Fixer la date d’observation.** Les résultats sont arrêtés au dernier jour du dernier mois facturé. À données identiques, les retards de paiement restent ainsi les mêmes d’une exécution à l’autre.
- **Centraliser les règles métier.** Les indicateurs de synthèse sont calculés dans un modèle SQL testé. Le rapport les reprend pour les afficher et les commenter.
- **Rendre les données manquantes visibles.** Le budget est chargé depuis un petit CSV versionné, appelé *seed* dans dbt. Un mois sans budget fait échouer les contrôles plutôt que de produire une comparaison incomplète.
- **Faciliter la prise en main.** DuckDB permet d’exécuter le projet localement, sans compte cloud ni serveur à configurer.

## Comment les résultats sont vérifiés

Le projet comprend **142 tests de données et 15 tests unitaires**. Ils couvrent plusieurs niveaux de vérification.

| Type de contrôle | Ce qu’il vérifie | Exemple |
|---|---|---|
| Tests de colonnes | Les clés, les champs obligatoires, les valeurs autorisées et les liens entre tables | Un statut de facture inconnu est signalé |
| Tests SQL spécifiques | Les règles propres au projet | Un prix d’abonnement négatif fait échouer les contrôles |
| Rapprochement des résultats | La cohérence entre les tables | La somme des montants par client correspond au total mensuel |
| Tests unitaires | Le résultat d’un calcul sur un scénario défini à l’avance | Une facture annulée contribue pour 0 €. Les délais de paiement restent vides tant qu’aucune facture n’est réglée |

L’intégration continue, ou **CI**, exécute automatiquement ces vérifications. Une Pull Request permet de proposer une modification du code. Lorsqu’elle cible `main`, [GitHub Actions](.github/workflows/dbt-ci.yml) régénère les données, contrôle le style SQL, reconstruit les modèles, lance les tests et génère le rapport. Chaque mise à jour de `main` déclenche également cette chaîne, puis la publication sur GitHub Pages si elle réussit.

## Reproduire le projet

### Construire les données et lancer les tests

Le projet utilise **Python 3.12**, également employé en CI. Depuis la racine du dépôt, sous Linux, macOS ou WSL :

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python scripts/generate_data.py
python scripts/load_raw.py
dbt build --profiles-dir .
```

Sous Windows PowerShell, créez et activez l’environnement avec les commandes suivantes, puis reprenez à l’installation des dépendances.

```powershell
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
```

La commande suivante vérifie les conventions SQL.

```bash
sqlfluff lint models tests
```

### Consulter le rapport et la documentation en local

Pour générer le rapport, [installez Quarto](https://quarto.org/docs/get-started/) (version 1.11.9 utilisée en CI), puis lancez la commande suivante.

```bash
quarto render reports/index.qmd
```

Ouvrez ensuite `reports/index.html` dans votre navigateur.

Ces deux commandes permettent de générer puis de consulter la documentation des modèles et de leurs dépendances.

```bash
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

### Se repérer dans le dépôt

```text
.github/workflows/   Contrôles et publication avec GitHub Actions
data/raw/            Fichiers CSV sources
seeds/               Budget mensuel
models/staging/      Nettoyage et typage des sources
models/intermediate/ Calendrier et revenu récurrent de fin de mois
models/marts/        Tables destinées aux analyses financières
reports/             Rapport financier et mise en forme
scripts/             Génération et chargement des données
tests/               Tests SQL spécifiques au projet
```

## Les limites du projet

Le périmètre est volontairement réduit pour rendre les calculs lisibles et vérifiables. Certains choix limitent ce que l’on peut en conclure ou reproduire.

- **Un volume réduit.** Les calculs peuvent être vérifiés à la main sur six clients et six mois. Les performances sur de gros volumes restent à évaluer.
- **Une facturation simplifiée.** Tous les montants sont en euros, sans TVA, avoirs, remises ni factures multi-lignes. Un paiement solde toute la facture. Les paiements partiels et les relances ne sont pas modélisés.
- **Des abonnements sans historique de prix.** Chaque abonnement conserve un prix unique. Les changements d’offre ou de tarif ne sont pas représentés. Un abonnement ouvert puis fermé dans le même mois n’apparaît pas dans le MRR de fin de mois. Les départs liés aux impayés ne sont pas identifiés séparément.
- **Un budget limité aux totaux mensuels.** Les objectifs ne sont pas détaillés par client ou par offre. Ils permettent de constater un écart, sans en établir à eux seuls la cause.
- **Des conventions de calcul à garder en tête.** Le DSO est calculé hors taxes, faute de TVA modélisée. La date d’arrêt dépend de la dernière facture et n’est pas encore paramétrable pour rejouer le rapport à une date passée. Les tables de facturation par client ne contiennent que les mois avec au moins une facture.
- **Un chargement complet à chaque exécution.** Les tables brutes sont remplacées, sans traitement incrémental permettant de ne charger que les données nouvelles ou modifiées.

## Les prochaines évolutions

- **Suivre les changements d’offre et de prix**, en conservant leurs versions successives avec les snapshots dbt.
- **Choisir la date d’arrêt du rapport**, en adaptant les calculs pour retrouver la situation à la date demandée.
- **Étendre les scénarios exécutés en CI**, par exemple avec une période sans aucun paiement, en complément des tests unitaires existants.
- **Compléter le calendrier de facturation par client**, pour représenter aussi les mois sans facture, après avoir défini les clients à inclure dans chaque période.
