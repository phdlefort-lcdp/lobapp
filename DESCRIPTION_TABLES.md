# Description des Tables de la Base de Données Ameli

Cette base de données contient des informations sur les activités législatives du Sénat français. Elle comprend **29 tables** avec des données sur les textes, amendements, sénateurs, commissions, sessions, etc.

## Vue d'ensemble des données

- **263 507 amendements** (table `amd`)
- **1 936 846 associations amendements-sénateurs** (table `amdsen`)
- **1 708 entités** (commissions, groupes politiques, sénateurs, etc.)
- **1 059 sénateurs** (table `sen_ameli`)
- **66 sessions** parlementaires
- **39 commissions** (table `com_ameli`)
- **22 groupes politiques** (table `grppol_ameli`)

## Tables principales

### 1. **txt_ameli** - Textes législatifs
**Structure** : 32 colonnes, **0 lignes** (table vide dans cette version)
- Contient les textes de lois (projets de loi, propositions de loi, etc.)
- Colonnes principales : `id`, `num`, `int` (intitulé), `datdep` (date dépôt), `natid` (nature), `lecid` (lecture)
- Statuts : urgent, discuté, loi finale, etc.

### 2. **amd** - Amendements
**Structure** : 36 colonnes, **263 507 lignes**
- Tous les amendements déposés au Sénat
- Colonnes principales :
  - `id` : identifiant unique
  - `subid` : référence au sous-amendement
  - `num` : numéro de l'amendement (ex: "COM-184")
  - `dis` : texte de la discussion (HTML)
  - `obj` : objet/motivation de l'amendement (HTML)
  - `datdep` : date de dépôt
  - `nomentid` : auteur de l'amendement
  - `txtid` : texte auquel l'amendement se rapporte
  - `etaid` : état de l'amendement
  - `typ` : type (A = amendement, etc.)

### 3. **amdsen** - Association Amendements-Sénateurs
**Structure** : 8 colonnes, **1 936 846 lignes**
- Lie les amendements aux sénateurs (auteurs, cosignataires)
- Colonnes principales :
  - `amdid` : référence à l'amendement
  - `senid` : référence au sénateur
  - `rng` : rang (0 = auteur principal, 1+ = cosignataires)
  - `qua`, `nomuse`, `prenomuse` : qualité, nom, prénom
  - `grpid` : groupe politique

### 4. **sen_ameli** - Sénateurs
**Structure** : 14 colonnes, **1 059 lignes**
- Informations sur les sénateurs
- Colonnes principales :
  - `entid` : identifiant de l'entité
  - `mat` : matricule (ex: "89017R")
  - `qua` : qualité (M., Mme, Mlle)
  - `nomuse`, `prenomuse` : nom et prénom d'usage
  - `nomtec` : nom technique
  - `grpid` : groupe politique
  - `comid` : commission principale
  - `comspcid` : commission spéciale
  - `hom`, `app`, `ratt` : honoraire, apparenté, rattaché

### 5. **com_ameli** - Commissions
**Structure** : 7 colonnes, **39 lignes**
- Liste des commissions du Sénat
- Colonnes principales :
  - `entid` : identifiant
  - `cod` : code (ex: "AFFECO", "DEVDUR")
  - `lib` : libellé court (ex: "CAE")
  - `lil` : libellé long (ex: "commission des affaires économiques")
  - `spc` : spéciale (O/N)
  - `codint` : code interne
  - `tri` : ordre de tri

**Exemples de commissions** :
- CAE : Commission des affaires économiques
- CDD : Commission du développement durable
- Commission spéciale sur la lutte contre le système prostitutionnel

### 6. **ent** - Entités
**Structure** : 3 colonnes, **1 708 lignes**
- Table de référence pour toutes les entités du système
- Colonnes :
  - `id` : identifiant
  - `typ` : type d'entité
    - **E** : 1061 entités (sénateurs, commissions, etc.)
    - **M** : 560 entités (mots, etc.)
    - **C** : 61 entités
    - **G** : 25 entités
    - **B** : 1 entité
  - `act` : actif (O/N)

### 7. **ses** - Sessions parlementaires
**Structure** : 4 colonnes, **66 lignes**
- Sessions du Sénat
- Colonnes :
  - `id` : identifiant
  - `typid` : type de session
  - `ann` : année
  - `lil` : libellé (ex: "2015-2016", "Première session extraordinaire de 2010-2011")

**Types de sessions** :
- Session Ordinaire : 28 sessions
- Session extraordinaire : 23 sessions
- Seconde session extraordinaire : 13 sessions
- Troisième session extraordinaire : 2 sessions

### 8. **grppol_ameli** - Groupes politiques
**Structure** : 6 colonnes, **22 lignes**
- Groupes politiques du Sénat
- Colonnes :
  - `entid` : identifiant
  - `cod` : code (ex: "UDI-UC", "SOC", "UCR")
  - `libcou` : libellé court
  - `lilcou` : libellé long
  - `codint` : code interne
  - `tri` : ordre de tri

**Exemples de groupes** :
- UDI-UC : groupe Union des Démocrates et Indépendants - UC
- SOC : groupe Socialiste, écologiste et Républicain
- UCR : groupe de l'Union Centriste et Républicaine

### 9. **nat** - Nature des textes
**Structure** : 3 colonnes, **9 lignes**
- Types de textes législatifs
- Colonnes : `id`, `lib`, `libcourt`

**Types** :
- Projet de loi (PJL)
- Proposition de loi (PPL)
- Proposition de résolution (PPR)
- Projet de loi organique (PJLO)
- Projet de loi constitutionnelle (PJLC)
- Nouvelle délibération
- Proposition de loi organique (PPLO)
- Proposition de loi constitutionnelle (PPLC)
- Motion référendaire

### 10. **lec_ameli** - Lectures
**Structure** : 3 colonnes, **9 lignes**
- Étapes de lecture des textes
- Colonnes : `id`, `lib`, `lecpreid` (lecture précédente)

**Lectures** :
- 1ère lecture
- 2ème lecture
- Commission Mixte Paritaire
- Nouvelle lecture
- 3ème lecture

## Tables de référence (petites tables)

### **mot** - Mots
5 lignes - Mots-clés ou libellés courts

### **typses** - Types de sessions
2 lignes - Types de sessions parlementaires

### **typsub** - Types de sous-amendements
2 lignes - Types de sous-amendements

### **typrect** - Types de rectificatifs
3 lignes - Types de rectificatifs

### **etatxt** - États des textes
4 colonnes - États possibles des textes législatifs

### **fbu** - ?
4 colonnes, 0 lignes - Table vide

### **w_nivrec** - Niveaux de réception
2 colonnes - Niveaux de réception

## Tables de liaison et relations

### **sub** - Sous-amendements
17 colonnes, **0 lignes** (vide)
- Sous-amendements liés aux amendements

### **sai** - ?
7 colonnes - Relations diverses

### **saisen** - ?
3 colonnes - Relations sénateurs

### **sea** - ?
4 colonnes - Relations diverses

### **sor** - ?
4 colonnes - Relations diverses

### **irr** - Irrecevabilités
7 colonnes - Amendements irrecevables

### **intora** - Intervenants oraux
10 colonnes - Intervenants dans les débats

### **orarol** - Rôles oraux
3 colonnes - Rôles dans les interventions orales

### **cab** - Cabinets
3 colonnes - Cabinets ministériels

### **gvt** - Gouvernement
5 colonnes - Informations sur le gouvernement

### **avicom** - Avis commissions
3 colonnes - Avis des commissions

### **avigvt** - Avis gouvernement
3 colonnes - Avis du gouvernement

### **amdsen** - Association amendements-sénateurs
8 colonnes, **1 936 846 lignes** - Table de liaison principale

## Relations principales

1. **txt_ameli** ← **amd** (amendements liés aux textes)
2. **amd** ← **amdsen** → **sen_ameli** (amendements liés aux sénateurs)
3. **sen_ameli** → **grppol_ameli** (sénateurs dans groupes politiques)
4. **sen_ameli** → **com_ameli** (sénateurs dans commissions)
5. **txt_ameli** → **nat** (nature des textes)
6. **txt_ameli** → **lec_ameli** (lectures des textes)
7. **txt_ameli** → **ses** (sessions parlementaires)

## Utilisation

Cette base permet d'analyser :
- Les amendements déposés au Sénat
- Les auteurs et cosignataires d'amendements
- Les groupes politiques et leurs activités
- Les commissions et leurs membres
- L'évolution des textes législatifs
- Les sessions parlementaires

## Notes importantes

- Certaines tables sont vides (`txt_ameli`, `sub`, `fbu`) - peut-être une version partielle des données
- Les données HTML dans `amd.dis` et `amd.obj` contiennent le contenu des amendements
- Les dates sont stockées en timestamp
- Les encodages peuvent avoir des problèmes d'affichage (caractères spéciaux)

