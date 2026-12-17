# Audit d'optimisation du code (15 décembre 2026)

Demande de Braincell1980 (15/12) : repérer les fonctions qui se répètent et les couches de code empilées au fil des versions. **Statut : rapport seulement, aucune ligne de code changée.** Braincell1980 choisit ensuite les morceaux, un à la fois, avec le skill `tessera-refactor`. Audit fait sur `next` au commit `cffd78f` (même commit que `main`, version 2.3.0), par Opus 5.5.

Périmètre : `Core/`, `Blocks/`, `Lists/`, `Options/`, `Extras/` (51 fichiers, 33 397 lignes). Hors champ : l'export / import et les données sauvegardées.

## En bref
- Le code se répète peu : `jscpd` trouve 590 lignes copiées sur 33 397 (1,8 %), 949 avec un seuil plus fin (2,8 %).
- **85 % de ces copies sont dans trois fichiers** : les listes au survol Amis, Groupe et Guilde (503 lignes sur 590). C'est le seul gros morceau.
- Le reste tient en petits outils écrits deux à quatre fois (5 à 40 lignes chacun) et en deux anciens noms gardés.
- Le premier indice se confirme en partie : `MakeRow`, `RowClick` et `RowMenu` se répètent bien (dans les listes). `Build` ×11 est en majorité légitime : chaque fenêtre construit la sienne.
- Aucune couche lourde empilée : un seul alias encore appelé par les tests, un seul jamais appelé, et deux commentaires d'en-tête périmés.

## Gain réel (mesuré le 17/12)
- Mémoire : le périmètre pèse 1,25 Mo une fois compilé (`luac5.1 -s`, fichier par fichier) ; les trois listes du point 1 en pèsent 49 Ko. Le point 1 ferait gagner environ 15 à 20 Ko, soit 1,5 % du code. Les données, fenêtres et textes en mémoire ne changent pas.
- Calcul : aucun gain, le jeu fait le même travail.
- Le gain est l'entretien : un correctif au lieu de trois dans les listes, et des listes futures (Quêtes, Réputations, Monnaies, Instances) qui ne coûtent que leur source et leurs colonnes.

## Méthode
1. `luaparse` (npm) découpe les 51 fichiers et liste 2 588 fonctions (dont 934 fonctions sans nom passées à `SetScript`, `pcall`, `table.sort`…). Pour chacune : fichier, lignes, et trois empreintes du corps (texte exact ; noms de variables effacés ; noms et valeurs effacés).
2. `jscpd` (npm) cherche le code copié, fonction ou non (seuils : 60 jetons, puis 35 jetons et 4 lignes).
3. Regroupement des fonctions de même nom dans trois fichiers ou plus.
4. Code mort : noms de fonctions cités une seule fois dans les fichiers du `.toc`, puis recherchés dans tout le dépôt (`tools/`, `Bindings.xml`).
5. Lecture des seules tranches suspectes (30 à 80 lignes), jamais des fichiers entiers.

Les scripts restent hors du dépôt. Pour refaire la mesure : `npx jscpd --format lua --min-tokens 60 Core Blocks Lists Options Extras`.

## Liste classée (gain d'abord, risque ensuite)

| # | Doublon | Fichiers | Gain estimé | Risque |
|---|---------|----------|-------------|--------|
| 1 | Squelette des listes de joueurs | `Lists/FriendsList.lua`, `GroupList.lua`, `GuildList.lua` | 400 à 550 lignes | Moyen |
| 2 | Fenêtres de saisie d'un nom ou d'un nombre | `Options/OptionsMine.lua`, `OptionsPages.lua`, `Blocks/ModulesProgress.lua` | 30 à 40 lignes | Faible |
| 3 | Outils des fenêtres modales (`Sliced`, `Listen`, `OnKey`) | `Options/OptionsDialog.lua`, `OptionsSkin.lua`, `OptionsStyleSample.lua`, `OptionsStyleWorkshop.lua`, `OptionsNewsDemo.lua`, `OptionsStyleGallery.lua` | 50 lignes | Faible |
| 4 | Navigation au clavier dans une grille de cartes | `Options/OptionsNewsDemo.lua`, `OptionsStyleGallery.lua` | 40 à 60 lignes | Moyen |
| 5 | Infobulle d'un objet DataBroker | `Blocks/Launchers.lua`, `Extras/Broker.lua` | 15 à 25 lignes | Faible à moyen |
| 6 | Petits outils redéfinis (`Rgba`, `Try`, `CVarNumber`, `On`, recharge d'un objet) | `Core/`, `Blocks/`, `Lists/VolumeList.lua` | 40 lignes en tout | Faible |
| 7 | Commentaires d'en-tête périmés | `Core/Core.lua`, `Options/Options.lua` | 0 ligne de code, notes justes | Nul |

### 1. Squelette des listes de joueurs (le gros morceau)
- **Constat.** Les trois listes (1 259 lignes en tout) partagent la même structure, fonction par fonction : `ShowIcons`, `Metrics`, `Tell`, `IsMe`, `Plain`, `Filter`, `RowMenu`, `RowClick`, `RowTooltip`, `FillRow`, `Draw`, `Reload`, `QueueReload`, `Scroll`, `MakeRow`, `HintText`, `Layout`, `Build`, `Show…List`, `Hide…List`. Lignes identiques (espaces ignorés) : 318 entre Amis et Groupe, 284 entre Amis et Guilde, 276 entre Groupe et Guilde. Corps identiques au caractère près : `MakeRow`, `Filter`, `Metrics` (Amis et Groupe), `QueueReload`, la fermeture au départ de la souris (`OnUpdate`) et deux scripts de la case de recherche (les trois listes). Le commentaire d'en-tête de `FriendsList.lua` le dit déjà : « Same idea as GuildList.lua ».
- **Ce qui change d'une liste à l'autre.** Le nom de la fenêtre (`TesseraFriendsList`, `TesseraGroupList`, `TesseraGuildList`), les réglages lus (`friendsListLook`, `groupListLook`…), les clés de texte, les colonnes d'une ligne, le menu (Guilde et Amis ont « Inviter », Groupe non) et la source des joueurs.
- **Proposition.** Un fichier d'outils commun (par exemple `Lists/PlayerList.lua`, exporté par une table sur `ns`) qui construit la fenêtre, la recherche, le défilement, les lignes réutilisées et la fermeture automatique. Chaque liste ne garde que sa source, ses colonnes et son menu. En deux étapes : d'abord les outils déjà identiques, puis `Build` et `Layout`.
- **Risque moyen.** Fenêtres au survol, clics, menu, recherche, molette, barre de défilement. Le faux jeu ne les couvre presque pas : 1 à 3 lignes par liste dans `tools/mock_run.lua`, aucune dans `tools/fuzz_blocks.lua`. **Avant de toucher : ajouter au faux jeu un relevé des lignes affichées, des clics et du filtre pour les trois listes**, puis comparer avant / après. Les noms des fenêtres restent les mêmes (les tests et peut-être d'autres addons les lisent). Test en jeu obligatoire (zip de test).
- **Hors du lot.** `VolumeList.lua` et `WhisperList.lua` ont une autre forme (préréglages de volume, historique de chuchotements). Elles ne partagent que `Metrics`, `HintText`, `Plain` et la fermeture automatique (environ 30 lignes) : à brancher sur l'outil commun seulement s'il existe déjà.

### 2. Fenêtres de saisie d'un nom ou d'un nombre
- `NamePopup` existe deux fois : `Options/OptionsMine.lua:34` (Mes styles et Mes dispositions) et `Options/OptionsPages.lua:532` (dupliquer un profil, nommer un profil importé). La fenêtre « Combien ? » de l'Objectif (`Blocks/ModulesProgress.lua:756`, `TESSERA_GOAL_COUNT`) reprend la même forme.
- La lecture de la case de saisie (`self.editBox or self.EditBox or (self.GetEditBox and self:GetEditBox())`) est écrite quatre fois en ligne, alors que `EditBoxOf` existe déjà dans `OptionsMine.lua:29`.
- **Proposition.** Un seul `NamePopup` (avec texte de départ facultatif) et un seul `EditBoxOf`, rangés dans `ns.OptionsTools`. La fenêtre de l'Objectif se charge avant les options : elle utiliserait l'outil seulement s'il vit dans `Core/` ou `Blocks/`.
- **Risque faible.** À vérifier en jeu : dupliquer un profil, renommer un style, entrer un nombre dans l'Objectif, Entrée et Échap.

### 3. Outils des fenêtres modales
- `Sliced` (texture découpée en neuf) : quatre copies de 12 lignes. Deux sont identiques (`OptionsDialog.lua:22`, `OptionsStyleWorkshop.lua:46`) ; `OptionsSkin.lua:124` et `Sample.Sliced` (`OptionsStyleSample.lua:18`) acceptent un argument de plus (`sub`) et peuvent servir aux quatre.
- `Listen` (clavier et manette coupés en combat) : trois copies de 5 lignes qui ne diffèrent que par la fenêtre (`OptionsDialog.lua:145`, `OptionsNewsDemo.lua:333`, `OptionsStyleGallery.lua:469`). `OnKey` suit le même schéma dans trois fichiers. `OptionsWindow.lua:558` (`ListenForUndo`) fait autre chose : à laisser.
- **Proposition.** `Skin.Sliced` et un `Listen(frame, on)` commun dans `ns.OptionsTools`.
- **Risque faible.** À vérifier en jeu : fenêtres de dialogue, galerie et démo du Quoi de neuf, au clavier et à la manette, hors combat puis en combat.

### 4. Navigation au clavier dans une grille de cartes
- `NewCard`, `CardAt`, `CloseRow` et une partie du dessin des cartes existent dans `OptionsNewsDemo.lua` et `OptionsStyleGallery.lua` (42 lignes copiées selon `jscpd` ; `CardAt` ne diffère que par le nom de la fenêtre et un `if` écrit autrement).
- `ShowMarks` porte le même nom dans les deux fichiers et dans `OptionsStyleWorkshop.lua`, mais fait un travail différent dans chacun : à laisser.
- **Proposition.** Un petit outil « grille de cartes » (trouver la carte voisine, la ligne la plus proche).
- **Risque moyen.** Navigation à la manette et accessibilité (règle de la 1.3) : test en jeu à la manette, texte agrandi.

### 5. Infobulle d'un objet DataBroker
- `Blocks/Launchers.lua:311` et `Extras/Broker.lua:211` écrivent la même suite : `OnTooltipShow`, sinon `OnEnter`, sinon `SimpleTooltip`. `Resolve` et `SimpleTooltip` existent dans les deux fichiers, avec des corps différents.
- **Proposition.** Un seul outil pour l'infobulle ; garder les deux `Resolve`, qui ne cherchent pas la même chose.
- **Risque faible à moyen** : le comportement dépend des autres addons (Titan Panel, Bazooka…). Test en jeu avec un addon DataBroker.

### 6. Petits outils redéfinis
- `Rgba` : corps identiques dans `Core/Core.lua:467` et `Core/Looks.lua:28`.
- `Try` : `Blocks/TraitsData.lua:10` redéfinit l'outil, alors que `TraitsData.lua` se charge après `Modules.lua`, qui l'exporte déjà (`Tools.Try`). La copie rend 3 valeurs au lieu de 12 ; les appels de `TraitsData.lua` sont à relire avant d'échanger.
- `CVarNumber` : `Blocks/ModulesSystem.lua:299` et `Lists/VolumeList.lua:32`, même résultat écrit deux fois.
- `On(field)` : cinq copies d'une ligne (`GoldTooltip`, `ModulesCharacter`, `ModulesProgress`, `ModulesSocial`, `GuildList`), dont quatre identiques.
- Temps de recharge d'un objet : même calcul pour la Pierre de foyer (`Blocks/ModulesWorld.lua:309`) et le kit de camp (`Blocks/ModulesForever.lua:367`).
- `SpellName` (`ModulesForever.lua:295`, `TraitsData.lua:161`) : **différents**, la version de `TraitsData.lua` a un repli `GetSpellInfo`. Une fusion garde ce repli ; elle ne change rien sur Forever tant que `C_Spell.GetSpellName` existe, ce qu'une sonde ou `tools/forever_api_check.py` doit confirmer d'abord.
- **Risque faible**, gain faible : un bon premier exercice pour la méthode du skill.

### 7. Commentaires d'en-tête périmés
- `Core/Core.lua:20-34` liste les fichiers sans leur dossier (« Changelog.lua » pour `Extras/Changelog.lua`) et oublie sept fichiers de `Core/` : `Layers`, `Looks`, `MyLooks`, `Placement`, `Profiles`, `GroupPin`, `DrawnIcons`.
- `Options/Options.lua:19` annonce « Debug report /tessera debug ». La commande n'existe plus dans `Core/Core.lua` (seul `bug` reste) : le rapport de débogage vit dans `TesseraDev.lua`, dans le dépôt privé.
- Aucun risque : des commentaires.

## Code mort
21 fonctions ne sont citées qu'une fois dans les fichiers de l'addon. Après recherche dans tout le dépôt :
- **18 servent ailleurs** : touches de raccourci (`Bindings.xml` : `Tessera_ToggleBlocks`, `Tessera_ToggleLock`, `Tessera_ToggleStreamer`, `Tessera_ToggleOptions`), commande `/tessera` (`SlashCmdList.TESSERA`), ou accès des tests (`tools/mock_run.lua` : `ns.OptionsFocusOrder`, `ns.HelpText`, `ns:HideDialog`, `ns.DialogState`, `ns.DialogClick`, `ns.BlockPicker`, `ns.WhatsNewBackButton`, `W.FocusedRow`, `dd.IsMenuOpen`, `dd.SetMenuOpen`, `ns.GlowAnimator`, `ns.GoldTooltipCoins`, `ns.GoldTooltipBars`). À garder.
- **`ns:ApplyThemeToBlocks`** (`Core/Themes.lua:959`) : ancien nom de `ApplyLookToBlocks`, appelé seulement par `tools/mock_run.lua` (2 appels). Les tests peuvent appeler le nouveau nom, puis l'alias part. 1 ligne.
- **`ns:TagCovers`** (`Core/Merge.lua:1038`) : « older name, kept for callers outside this file », mais aucun appel dans ce dépôt. `Tessera-dev` n'a pas été lu : vérifier `TesseraDev.lua` avant de retirer. 1 ligne.
- **`Skin.Readable`** (`Options/OptionsSkin.lua:62`) : jamais appelée. 1 ligne.
- Le code coupé par décision (`ns.HD_ICONS_ON = false`, icônes HD, 27/11) n'entre pas dans cette liste : **à ne pas toucher**, il attend nos propres dessins.

## Vu, légitime, à laisser
- **`Build` ×11** : chaque fenêtre (listes, dialogue, galerie, démo, sélecteur de blocs, atelier, `Core.lua`) construit la sienne. Seul le triplet des listes est vraiment copié (point 1).
- **`Refresh` ×37, `OnAccept` ×21, `Activate` ×13, `Step` ×10** : petites fonctions de rappel au nom courant, corps tous différents.
- **Styles de `Core/Themes.lua`** : les fonctions `block` et `window` de chaque style ont la même forme mais pas les mêmes couleurs. Ce sont des données. Une fonction qui les fabriquerait gagnerait environ 60 lignes mais rendrait chaque style plus dur à lire, et les clés de style touchent aux données sauvegardées. À laisser.
- **Minuteries** : `ns:UpdateFades` (10 fois par seconde) s'arrête à la première ligne quand aucun bloc ne s'estompe ; la minuterie principale (0,25 s) respecte l'intervalle de chaque bloc. Rien à gagner en mémoire ni en temps de calcul de ce côté.
- **Anciens noms de réglages** (`Options/OptionsWindow.lua:315`) : ils servent à la recherche des options (un joueur qui tape l'ancien nom). À garder.

## Points de vigilance (pas des doublons)
- **`Options/OptionsWindow.lua`** : une fonction y atteint 46 upvalues, pour une limite de 50 dans `tools/check_locals.py` (60 pour Lua). À découper avant d'y ajouter quoi que ce soit.
- **Très longues fonctions** : `BuildBlockPage` (572 lignes, `Options/OptionsBlocks.lua:380`, fichier à 109 locales), `ns:UpdateLayout` (217, `Core/Merge.lua:624`), `BuildPanel` (203, `Options/OptionsWindow.lua:595`), `BuildTopicPage` (200, `Options/OptionsHelp.lua:155`). Les découper rend le code plus lisible sans gain de mémoire ; risque moyen. Seulement si Braincell1980 le demande.

## Ordre conseillé
1. Point 7 (commentaires) et les trois lignes de code mort : sans risque, une seule fois.
2. Point 6 (petits outils) : roder la méthode du skill sur un gain faible.
3. Points 2 et 3 (fenêtres) : faible risque, test en jeu court.
4. Point 1 (listes) : le seul gain qui compte, après les tests du faux jeu ; un zip de test.
5. Points 4 et 5 : à la fin, avec un test à la manette et un addon DataBroker.
