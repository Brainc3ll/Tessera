# Sources et études des autres

Ce qu'on a appris en lisant d'autres addons, le code de Blizzard et les retours d'autres développeurs (sorti de `IDEES-FUTUR.md` le 25 octobre 2026). Les idées qui en découlent pour Tessera sont reprises dans `docs/IDEES-FUTUR.md` ou `docs/A-REPRENDRE.md`.

## Autres addons de barres et d'interface

### Idées tirées des autres addons de barres (13 octobre 2026)

Comparaison avec Titan Panel, Arcana (ex-ChocolateBar), Bazooka, XIV_Databar Continued,
TitanData Texts, ForeverPlus et les textes de données d'ElvUI. Liste du plus simple au plus
compliqué ; Braincell1980 choisit la version de chaque idée.

1. [Fait, rc4] Taille des infobulles réglable (option globale).
2. [Fait, rc4] Infobulle seulement en tenant Alt (option globale).
3. (Pas de combats de mascottes sur Forever pour le moment : mis de côté, voir plus bas.)
4. [Fait, rc4] Coût de réparation et état de chaque pièce dans l'infobulle de durabilité.
5. Fondu des barres en entrant ou en sortant de combat (au lieu de les masquer d'un coup).
6. Or filtré : tous les personnages / ce jeu de règles / ce jeu de règles et cette faction / ce personnage.
7. [Fait, rc4 : mana seulement, le jeu ne donne pas la régénération de vie] Régénération de vie et de mana (nouveau bloc).
8. [Fait, rc4] Statistiques du personnage (critique, hâte, toucher, puissance d'attaque et des sorts, armure, esquive) (nouveau bloc).
9. [Fait, rc4] Méthode de butin du groupe (maître du butin, seuil, /roll) (nouveau bloc).
10. Zones dans un groupe : gauche / centre / droite, le centre restant centré quand les largeurs changent ; réglage par groupe et option globale. (L'alignement du texte dans chaque bloc existe déjà, onglet Blocs > Texte.) Validé, plutôt pour la v1.1. Intérêt surtout pour les barres pleine largeur (dispositions barre des tâches). Exigence de Braincell1980 : à expliquer très très clairement (infobulles, aide, visite rapide, exemple visuel gauche / centre / droite, changelog).
11. Mélangeur de volume : une glissière par canal dans l'infobulle du bloc volume.
12. Micro-menu : un bloc qui ouvre tous les panneaux du jeu.
13. Bloc de voyage : pierre de foyer + téléportations de classe, clic droit pour choisir.
14. Recharges de métiers sur tous les personnages (Étoffe lunaire, transmutations...).
15. Options chargées seulement à l'ouverture (moins de mémoire en jeu) : gros chantier, avec le nettoyage du code.

#### À garder pour plus tard (pas sur Forever, pour une version multi-versions)
- Grande Chambre forte, clés mythiques +, téléportations mythiques +.
- Changement de spécialisation de butin.
- Masquer les barres pendant les combats de mascottes (pas sur Forever pour le moment).
- Outils de raid (appel, compte à rebours, marqueurs) : à revoir selon la demande.

### Idées tirées de FlareUI 2.1.1 (17 octobre 2026)

- [Fait, rc6] Style FlareUI : lignes bronze éteint (#9C7A4A) entre les blocs collés, barres de progression à la texture « FlareUI Forever », couleurs des seuils adoucies (palette « FlareUI » de ses cadres d'unité).
- Recherche dans les options, avec sous chaque résultat l'endroit du réglage (« Blocs › Tous les blocs › Cadre »), comme la fenêtre de réglages de FlareUI. Plutôt en 1.1.
- Style « Forever » fait de l'anneau bronze et de la plaque des cadres d'unité du jeu (atlas `UI-HUD-UnitFrame-*-PortraitOn`), avec les icônes en médaillon. FlareUI découpe déjà une image en rond sur Forever (masque) : la question des masques (voir « Formes de blocs ») a sa réponse. Avec la version « look ».

### FlareUI 7.4.2, module Data Bar (24 décembre 2026, lu par Sonnet 5.6)

`Modules/DataBar.lua` (MIT), désactivé par défaut : une barre, trois sections (gauche, centre, droite) remplies par cases à cocher, horloge au centre exact, réordre à la souris, mode Édition. Clics : boutons sécurisés posés sur `UIParent` qui pressent les boutons de Blizzard. Factions : `DB.Factions()` ouvre les groupes fermés le temps de la lecture puis les referme.

### FlareUI 4.0 (7 novembre 2026)
- Charge sur Forever (Interface 16001). **Licence MIT** désormais (fichier LICENSE.txt, Malkkav) : code et données réutilisables en le créditant.
- Réglages dans `FlareUI2_DB` (l'ancien `FlareUI_DB` est importé une fois) : Tessera lisait déjà les deux.
- Police de la barre d'XP : toujours `profile.actionbars.hotkeyFont` (Arial Narrow, OUTLINE par défaut), avec maintenant une **ombre** (`enableShadow`, active par défaut) : les styles FlareUI de Tessera suivent cette ombre (1.1.2).
- Médias toujours là : « FlareUI Forever » (barres), « FlareUI Thin / Thick / Frames » (bordures).
- Tous les cadres connus de Tessera existent encore ; nouveaux cadres repérés dans son code : `FlareUI_UF_TargetOfTarget`, `FlareUI_UF_TargetOfFocus`, `FlareUI_Party`, `FlareUI_Raid`, `FlareUI_Boss` (ajoutés à `ns.KNOWN_UI_FRAMES`).
- Nouveautés à suivre : mode manette (`GamepadMode.lua` : bascule le CVar InputDeviceInterfaceStyle, proposée à la première pression d'une manette) et menu radial (`RadialMenu.lua`) : utile pour la 1.3 de Tessera (navigation à la manette). Un module DamageMeter. Son sac de minicarte (`FlareUI_MinimapBag`) utilise LibDataBroker / LibDBIcon : Tessera le connaissait déjà.


### FlareUI 6.0.1 (11 novembre 2026, comparé à la 5.1.2)
- Licence MIT, TOC 16001 (Forever). Sauvegardes toujours `FlareUI2_DB`, `FlareUI_DB` ; médias LibSharedMedia lus par Tessera toujours là (« FlareUI Thin », « FlareUI Thick », « FlareUI Frames », « FlareUI Forever ») ; nouvelles polices Marcellus et Roboto Condensed Bold.
- Fenêtre de réglages refaite (`Settings/Panel.lua`) : bords des boîtes bronze 0.55/0.42/0.24, survol 0.78/0.6/0.34, sélection 1/0.84/0.5, texte or 0.91/0.77/0.42 ; surlignage des listes 0.79/0.65/0.35 à 12 % ; boîtes noires à 28 % ; fond de roche du jeu (`Interface\FrameGeneral\UI-Background-Rock`) sous un voile brun 0.05/0.038/0.026 à 35 % ; cadre « bronze lourd » de l'écran des personnages (atlas `heavybronze-frame-basic`, étiré à la main), cadre des bulles d'aide en secours ; titres en Friz Quadrata, texte en Roboto Condensed. Barre d'XP inchangée (0.80/0.60/0.34).
- Repris dans Tessera (1.3.1) : style « Bronze et or » (`flareui6`). Cadre bronze lourd pas repris (FlareUI l'étire à la main ; un essai en tranches a cassé chez lui) : bordure « FlareUI Thick » à la place.
- Manette : voir `docs/IDEES-FUTUR.md`, « Ce que FlareUI 6.0 apprend pour la manette ».
### Ce qu'on a appris d'EllesmereUI 9.6.1 (21 octobre 2026)
Licence « tous droits réservés » : idées seulement, aucun code ni donnée repris.
- Son style « moderne » des barres de données : fond 0.067 à 95 %, comme notre style EllesmereUI (rien à changer).
- [Fait, 1.0.0, pas testé en jeu] Cadres ajoutés à `ns.KNOWN_UI_FRAMES` (avertissement de chevauchement seulement, pas d'aimantation) : `EllesmereUIUnitFrames_Player`, `_Target`, `_Focus`, `_Pet`, `_TargetTarget`, `_FocusTarget`, `EllesmereUIPlayerAuraBars_Buffs` / `_Debuffs`, `EllesmereUIQTBackground` (suivi des quêtes), `EllesmereUIMicroMenu`, `ERB_CastBarFrame`, `EllesmereEAB_XPBar_*`.
- Une seule version pour Retail et Forever : un .toc avec `## Interface: 120000, ..., 120105, 16001`, et un module propre à Forever livré seulement avec un .toc `_Camelot` (le suffixe que seul le client de WoW Forever lit). Utile si la version Retail revient un jour.
- Ses barres de données (concurrentes de Tessera) : blocs Voyage (pierres de foyer, téléportations), Micro-menu, Fournitures (composants et munitions par classe), Grande Chambre forte, Écus, et un bloc LDB (il affiche les objets DataBroker, donc aussi les blocs partagés par Tessera). Mise en page : un bloc « remplissage » qui prend la place restante et un bloc « toujours centré » (rejoint l'idée des zones gauche / centre / droite).
- Idées de blocs Forever vues dans ses « Forever Essentials » : temps de vol restant, niveaux de la zone, compétence de cueillette, menace.

### ElvUI 16.00 et Tukui 20.463 (21 octobre 2026)
- [Fait, 1.0.0, pas testé en jeu] Cadres d'ElvUI dans `ns.KNOWN_UI_FRAMES` (seulement quand ElvUI est chargé) : `ElvUF_Player`, `_Target`, `_TargetTarget`, `_Focus`, `_Pet`, `ElvUIPlayerBuffs` / `Debuffs`, `ElvUI_ExperienceBar` (aimantation), `ElvUI_ReputationBar`, `ElvUI_MinimapHolder`, `ObjectiveFrameHolder`, `LeftChatPanel` / `RightChatPanel`, `ElvUI_MicroBar`, `ElvUI_StanceBar`, `ElvUI_BarPet`, `ElvUI_Bar1` à `15`.
- Notre style ElvUI lit toujours les bons réglages (`E.media.backdropfadecolor`, `bordercolor`, `E.db.general.valuecolor`, police) ; mêmes valeurs par défaut.
- Les textes de données d'ElvUI affichent les objets DataBroker : les blocs partagés par Tessera peuvent y apparaître.
- ElvUI charge sur Forever grâce aux directives du .toc (`[AllowLoadGameType camelot]` dans le titre ; « camelot » = WoW Forever).
- Tukui 20.463 n'a pas de .toc pour Forever (Classic, Mists, Retail seulement) : rien à faire ; un style Tukui reste possible plus tard.

### DaylightUI 1.6.9 (12 novembre 2026)
- Charge sur Forever (`## Interface: 16001`). Suite de modules (UnitFrames, ActionBars, Buffs, Quests, Chat, InfoPanel, Bags, Tooltip, Skins, QoL, Nameplates) autour d'un cœur.
- **Licence : tous droits réservés.** Rien du code, des images ni des dispositions ne se copie. Chaque dossier a un `AGENTS.md` qui le dit aux assistants IA. Seule porte ouverte : les plugins qui tournent par-dessus et ne contiennent rien de lui, via son API publique (`DaylightUI/API.md`, version 1.3). Tessera n'utilise que les appels promis : `API.Skin`, `API.Font`, `API.Accent`.
- Style Aurore (1.4.0) : avec l'addon, `API.Skin(bloc, { borderPx, bgAlpha })` dessine ombre, bord arrondi et fond sur un cadre enfant que DaylightUI garde pour de bon ; Tessera le cache (`Hide`) quand le style change. Sans l'addon : imitation à valeurs arrondies exprès (fond sombre, bord fin), pas ses constantes. Version de l'API différente de 1 : imitation.
- Son bord par défaut fait 8 px (« bord épais » de fenêtre) : trop pour un bloc, donc Tessera passe `borderPx` entre 1 et 4 (réglage « taille du bord » du bloc).
- Limites connues, à voir en jeu : les blocs fusionnés gardent chacun leur contour arrondi (Tessera ne dessine pas les raccords) ; les couleurs de bord et de fond du bloc n'agissent plus ; la taille d'un cadre qui change n'est pas redonnée à l'API (« appeler de nouveau après un redimensionnement »).
- Cadres lus dans son code et ajoutés à `ns.KNOWN_UI_FRAMES` : `DaylightUIFrame_<unit>` (player, target, targettarget, pet, focus), `DaylightUIBuffs`, `DaylightUIDebuffs`, `DaylightUIQuestTracker`, `DaylightUIChat`, `DaylightUIInfoPanel`, `DaylightUIDataBar`. Sa barre d'XP n'a pas de cadre propre (elle vit dans le panneau d'infos) : pas d'aimantation. `DaylightUIReputationBar` existe, non ajouté. Minimap : celle du jeu.
- Il lit LibDataBroker dans son panneau d'infos (`InfoPanel/Broker.lua`) : les blocs partagés par Tessera peuvent y apparaître.

### Fenêtres de démarrage des interfaces et versions du 12 novembre 2026 (FlareUI 6.0.3, ElvUI 16.01, EllesmereUI 9.8.4, GW2 UI 12.1.7, DaylightUI 1.6.9)
Contrôle de sécurité fait : rien de malveillant, pas d'instruction cachée pour une IA (le seul texte adressé aux IA est la notice de licence de DaylightUI, `AGENTS.md`). Les `loadstring` sont l'import de profil d'ElvUI et une table de zones chez DaylightUI.
- Toutes les cinq chargent sur Forever (`16001` dans le .toc). Licences : FlareUI MIT ; ElvUI et EllesmereUI « licence personnalisée, tous droits réservés » (idées seulement) ; DaylightUI tous droits réservés ; GW2 UI : aucune licence trouvée dans le zip (idées seulement).
- Tous les noms de cadres déjà dans `ns.KNOWN_UI_FRAMES` (FlareUI, EllesmereUI, ElvUI, GW2 UI) existent encore dans ces versions (recherche du texte du nom ; vérifie la présence, pas l'usage). `Frame_targettarget` et `Frame_pet` de DaylightUI sont fabriqués (`"DaylightUIFrame_" .. unit`), d'où l'absence du texte.
- **Fenêtres de premier lancement (lues dans le code), à laisser finir avant les fenêtres de Tessera :**
  - DaylightUI : `DaylightUIInstaller` (installateur, 1 s après la connexion), `DaylightUITour` et `DaylightUITourAsk` (visite guidée et sa question).
  - FlareUI : `FlareUI_Tour` (dix pages, ouverte 2 s après la connexion si aucun module n'est actif ; une seule fois, `welcomeSeen`), `FlareUI_Welcome` (petite fenêtre, interface manette).
  - ElvUI : `ElvUIInstallFrame` (installateur, tant que `install_complete` manque), `PluginInstallFrame` (installateur de plugins), `ElvUITutorialWindow` (tutoriel, après l'installation).
  - EllesmereUI : `EUIFirstInstallPopup` et `EUIFirstInstallDimmer` (choix des modules, à la connexion, avant sa fenêtre de conflits).
  - GW2 UI : `GwWelcomePage` (version « WELCOME » = première fois). À une mise à jour de version, il ouvre `GwSettingsWindow` (changelog) : non ajouté.
- GW2 UI n'a pas de style dans Tessera. Il enregistre dans LibSharedMedia les polices « GW2_UI » et « GW2_UI Light » (ses bords et fonds sont des images à lui, non partagés). Un style imitation (fond sombre, bord fin, sa police si présente) resterait possible : à décider par Braincell1980.

### GW2 UI 12.0.0 (21 octobre 2026)
- Charge sur Forever (même .toc multi-versions qu'ElvUI, `[AllowLoadGameType camelot]`).
- [Fait, 1.0.0, pas testé en jeu] Cadres dans `ns.KNOWN_UI_FRAMES` (seulement quand GW2_UI est chargé) : `GwPlayerUnitFrame`, `GwTargetUnitFrame`, `GwFocusUnitFrame`, `GwPlayerPetFrame`, `GwPlayerPowerBar`, `GwPlayerClassPower`, `GwQuestTracker`, `GwExperienceFrame` (aimantation), `Gw2MicroBarFrame`, `GwStanceBar`, `GwTotemBar`.
- Style GW2 UI possible (1.1) : avec l'addon, son fond d'infobulle (LSM « GW2_UI_2 ») et sa bordure (`textures/uistuff/ui-tooltip-border.png`, pas dans LSM : à enregistrer par Tessera), sa police Menomonia (LSM « GW2_UI »), texte crème (#FFEDBA) ; sans l'addon, une imitation (gris foncé, fine bordure claire, police du jeu).
- Style Tukui possible aussi (fond gris 0.11, bordure noire, police « Tukui »), mais Tukui ne tourne pas sur Forever : intérêt faible, plutôt pour une version Retail.

## Code de Blizzard, API et retours d'autres développeurs

### Code de l'interface de Blizzard pour Forever (25 octobre 2026)

Source donnée par Braincell1980 : [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source), branche `forever` (code Lua/XML de l'interface du client, version 1.60.1 au 22/10). Dans ce code, Forever s'appelle « Camelot » (`[AllowLoadGameType camelot]`, dossiers `Camelot/`). Cloner : `git clone --depth 1 -b forever https://github.com/Gethe/wow-ui-source`. Plus fiable que la doc d'Atraeau pour savoir ce que le client charge vraiment.

Réponses trouvées le 25/10 :
- **Réglages d'accessibilité de Forever** (`Blizzard_SettingsDefinitions_Frame`, `_Shared`) : mode daltonien et filtre daltonien (CVars `colorblindMode`, `colorblindSimulator`, `colorblindWeaknessFactor`), effets d'écran alternatifs pour la photosensibilité (`overrideScreenFlash`), mal des transports et secousses de caméra / d'interface, taille du curseur, taille minimale des noms, pavé de déplacement, icônes et infobulles de ciblage doux, narrateur d'écran et synthèse vocale, alertes sonores de combat, sous-titres.
- **Absents de Forever** (chargés seulement sur Retail) : taille du texte de l'interface et contraste du texte des quêtes. Les options « taille du texte » et « contraste élevé » de Tessera ne font donc pas doublon.
- Tessera peut **suivre** : `colorblindMode` (palette daltoniens de Tessera automatique), `overrideScreenFlash` (pas de clignotement des blocs, alertes sans flash), secousses d'interface réduites (moins d'animations dans Tessera), la voix du narrateur pour une lecture vocale.
- **Horloge** : l'alarme de l'horloge de Blizzard existe sur Forever (`Blizzard_TimeManager`, fichier `Camelot/`). Pour « Je m'arrête à 23h » (bloc Session) : ne pas recoder, ouvrir l'horloge de Blizzard. Idée pour la 1.0.1, à valider : un clic (droit ou Alt) sur le bloc Heure ouvre l'horloge (alarme, chronomètre) ; le clic gauche ouvre déjà le calendrier.
- **Bateaux et zeppelins** : aucun horaire dans le code de l'interface. Il faudrait les apprendre en jeu, comme Ultimate Panel. Temps de vol : pas de durées fournies non plus.

### Retours d'autres développeurs d'addons avec IA (Reddit r/wowaddons, 25 octobre 2026)

Fil « AI assisted addon development questions », copié par Braincell1980.
- **Repris** : le code de l'interface de Blizzard (`Gethe/wow-ui-source`, branche `forever`) et la liste des fonctions, CVars et événements du vrai client Forever (`Ketho/BlizzardInterfaceResources`, branche `forever`). Nouveau test `tools/forever_api_check.py`, aussi sur GitHub à chaque envoi : 52 fonctions `C_` utilisées, toutes présentes sur Forever ou avec un repli (`C_AddOns.GetAddOnMemoryUsage` manque, le global `GetAddOnMemoryUsage` prend le relais).
- Niveaux de risque T0 / T1 / T2 et relecture séparée des changements T2 : skill `tessera-gate2`. Tri des retours joueurs : `tessera-report-triage`. Nettoyage de la 1.1 : `tessera-refactor`.
- Pièges cités, déjà évités par Tessera : valeurs secrètes (lues dans `pcall`), remplacer des fonctions de Blizzard (jamais ; règle écrite dans le README).
- **UIForever** : trois développeurs disent que leurs addons, corrects en jeu, y ont des bugs visuels. Bon pour un premier coup d'œil, jamais une preuve.
- **1.1 (mesures)** : Forever a l'outil de performances des addons de Blizzard (`Blizzard_AddOnPerformance`) et `C_AddOnProfiler` (temps processeur par addon). Mesurer avec eux avant / après l'optimisation, ne pas recoder un profileur.
- **Idée 1.2** : le bloc Mémoire pourrait montrer aussi le temps processeur par addon (`C_AddOnProfiler.GetAddOnMetric`), à sonder en jeu.
- **Avant de poster sur r/wowaddons** : la règle 1 du sous-forum porte sur la qualité du code, la responsabilité et la **déclaration de l'IA**. La section « À propos du projet » des descriptions le fait déjà ; la reprendre dans le post. Le reproche fréquent : « des clones d'addons qui existent déjà » ; la règle « bloc de base ou propre à Forever » y répond.
- Wiki de référence pour l'API : warcraft.wiki.gg (pas l'ancien wowpedia).

#### Deuxième fil Reddit (« AI-assisted addon development », il y a 7 mois, lu le 25/10)
- **JBurlison/WoWAddonAPIAgents** (MIT, février 2026, pour Copilot, Retail 12.0) : skills par domaine de l'API. Utile surtout pour les valeurs secrètes : `issecretvalue`, `canaccessvalue`, `scrubsecretvalues`, `hasanysecretvalues`, `issecrettable` existent toutes sur Forever (liste de Ketho). **Idée 1.1** : là où Tessera protège une lecture par `pcall` seulement à cause des valeurs secrètes, tester `issecretvalue` / `scrubsecretvalues` (plus clair, moins coûteux) ; garder `pcall` pour les fonctions propres à Forever qui peuvent disparaître. Rappel de ce fil : `SendAddonMessage` est bloqué en instance (Tessera ne l'utilise pas ; à retenir pour un partage d'horaires de bateaux).
- **falkicon/mechanic** (GPL, alpha, déclare WoW Forever 16001) : addon de diagnostic + outil de bureau (Python) qui met en file des bouts de Lua ou des tests d'API, recharge en jeu et relit les résultats dans les SavedVariables. Même idée que nos sondes de `TesseraDev.lua`, en automatisé. Pas pour nous aujourd'hui : il faut l'outil sur le PC de Braincell1980 (Windows le mieux pris en charge, il est sous Fedora) et un ordinateur relié à la session. Licence GPL : s'en inspirer, ne rien copier dans Tessera (MIT). Pas de risque de bannissement : il n'utilise que l'API des addons.

#### Troisième fil Reddit (« What would I need to make an addon? », lu le 25/10)
Fil pour débutants ; trois choses servent :
- **Atlas de Blizzard** (`:SetAtlas`, addon Texture Atlas Viewer) : les images du jeu prêtes à l'emploi. Pour la 1.3 (« Comme chez Blizzard », styles HD), la liste des atlas du vrai client Forever est dans `Ketho/BlizzardInterfaceResources`, branche `forever`, `Resources/AtlasInfo.lua` : choisir là-dedans, rien de dessiné à la main.
- **WowLua** (addon « bac à sable » Lua en jeu) : pour une petite sonde, Braincell1980 pourrait coller quelques lignes dans WowLua au lieu d'attendre un zip de test. À vérifier : existe-t-il pour Forever ?
- **townlong-yak.com/framexml** : le code de Blizzard lisible dans un navigateur, pour montrer une fenêtre ou une fonction à Braincell1980.

#### forever-addon-kit (Thunderz96, MIT, relevés de la bêta, septembre 2026 ; lu le 25/10)
Relevés faits sur le vrai client, page par page. Vérifié pour Tessera :
- **Événement inconnu = erreur qui arrête le fichier** : les 49 événements que Tessera enregistre existent tous dans la liste de Ketho pour Forever (1 814). À ajouter un jour à `tools/forever_api_check.py`.
- **Piège du numéro de version** (`GetBuildInfo() >= 100000` pour « client moderne », Forever répond 16001) : Tessera ne lit `GetBuildInfo` que pour le rapport de bug, pas de souci.
- **`ReloadUI()` protégé** sur la bêta : à vérifier avant la 1.0.0 (voir `docs/archive/HISTORIQUE-1.0-1.3.md`).
- **Plafond de 100 erreurs Lua par session** : après, le client ne transmet plus rien. Si Braincell1980 voit une avalanche d'erreurs, la première compte, pas les suivantes.
- Les sauvegardes jamais relues (bug de la bêta de septembre) : corrigé depuis, les profils de Tessera survivent aux reconnexions dans les tests de Braincell1980.
- Boîte à outils des valeurs secrètes plus complète que prévu (`C_Secrets`, 27 questions, `canaccesssecrets`, `scrub`…) ; la santé est secrète en combat, les montants de dégâts (`UNIT_COMBAT`) non : utile pour le bloc DPS de la 1.2.
- Liste d'autres projets Forever à lire pour la technique (BetterBlizzFrames, forever-addon-dev, hated-wow-mcp, smore-skills pour le camping).

#### WoWAddonDevGuide (Amadeus-, lu le 25/10)
Guide de développement d'addons en 16 fichiers, écrit par Claude avec relecture humaine, pour Retail jusqu'à 12.0.5 (mai 2026). Rien sur Forever. Pas de licence dans le dépôt : le lire, ne rien copier.
- Utile pour la 1.1 : `12a_Secret_Safe_APIs.md` (toutes les fonctions des valeurs secrètes, avec exemples : passer une valeur secrète directement à `SetText`, `canaccessvalue`, `scrubsecretvalues`…) et `05_Patterns_And_Best_Practices.md` (performances). À vérifier contre la liste de Ketho pour Forever avant d'utiliser une fonction.
- Ses commandes pour Claude Code (agent « WoWAddon-Expert », `/wow`) : pas besoin, CLAUDE.md et les skills Tessera font ce travail.


### Notes de l'API de WoW Forever 1.60.1 (warcraft.wiki.gg, lu le 25/10)
- `GetFrameStrata` peut renvoyer une valeur secrète (nouvel aspect secret `FrameStrata`) : `Layers.lua` le gère déjà (repli sur "DIALOG") ; `SecureClicks.lua` ne le lit que sur les blocs de Tessera.
- Le Mode Édition enregistre une disposition pour clavier-souris et une pour la manette.
- « Forever » est accepté comme alias de « Camelot » dans les suffixes de .toc.
- Cadres du joueur, de la cible, du familier, du focus et l'en-tête de la minicarte ont été redessinés : à garder en tête pour `ns.KNOWN_UI_FRAMES` (chevauchements).
- `SendChatMessage` en « EMOTE » demande un clic hors instance ; GUID des créatures masqués contre la détection des couches (pas de bloc « couche » possible par ce biais).

## Le Discord WoWUIDev (25 octobre 2026)

Serveur des créateurs d'addons (WowAce, WoWInterface) ; Braincell1980 y est. Notes épinglées par Funkeh et Stanzilla :
- **Forever** : `.toc` en `16001` obligatoire (déjà le cas), Forever compte comme « mainline » ; `UnitName("unit")` renvoie prénom et nom ; `GetRealmName()` renvoie une étiquette de ruleset (« Classic Beta PvP ») qui peut changer, à ne pas utiliser : Tessera range maintenant les données par nom complet seul (unique sur tous les rulesets). `WOW_PROJECT_ID` = 18 (`WOW_PROJECT_CAMELOT`, nom susceptible de changer) : Tessera ne s'en sert pas. Un seul `.toc` avec plusieurs versions (`## Interface: 120100, 16001`) et `[AllowLoadGameType camelot]` pour un fichier propre à Forever, si un jour Tessera vise aussi Retail.
- **Règles de Blizzard pour les addons** (UI Add-On Development Policy) : gratuit, aucune version payante ; code lisible (pas d'obfuscation) ; pas de nuisance pour les serveurs ou les autres joueurs (chat, disque, FPS) ; **pas de publicité dans l'addon** ; **pas de demande de dons dans le jeu** (seulement sur la page de l'addon : un lien « café » ira sur CurseForge, jamais dans l'onglet À propos) ; contenu compatible avec la classification « T ». Tessera respecte tout ça.
- **Outils** : Warcraft Wiki (API), townlong-yak.com (FrameXML, chaînes du jeu, documentation de l'API, « Globe » qui signale les fonctions retirées), wago.tools (fichiers et identifiants du jeu), le suivi des bugs de l'interface de Blizzard (github.com/Stanzilla/WoWUIBugs) pour signaler un bug de l'API de Forever, le packager de BigWigs (déjà utilisé par `release.yml`).

### Manette de Forever, vue sur le web (14/11/2026, Sonnet 5.5)
- Blizzard, « Explore WoW: Forever with a Gamepad » (3/11) : manette en état bêta, améliorations prévues. https://worldofwarcraft.blizzard.com/news/24316974/
- Warcraft Tavern, guide manette : activer « Gamepad (Alpha) » dans les options ; certains menus et invites, surtout en bêta, demandent encore la souris. https://www.warcrafttavern.com/forever/guides/controller/
- Easy Controller Forever (CurseForge) : n'écrit jamais dans le chat et se coupe en combat pour éviter blocages et gels. https://www.curseforge.com/wow/addons/easy-controller-forever
- Controller Forever (CurseForge) : couche manette qui travaille avec l'interface manette de Forever au lieu de la remplacer ; demande l'alpha activée. https://www.curseforge.com/wow/addons/controllerforever

### FlareUI 6.5.1 (14 novembre 2026)
- Fenêtre de réglages (`Settings/Panel.lua`, `Settings/Registry.lua`) : onglets par module, chaque section dans son cadre avec Réinitialiser, lignes « half » deux par ligne, lignes enfants indentées. Modèle de la réorganisation des options de Tessera 1.5.0 (`docs/archive/PLAN-reorganisation-options.md`).

### FlareUI 7.0.16 : comment la fenêtre de réglages obtient son rendu (25 novembre 2026, Sonnet 5.5)
Zip envoyé par Braincell1980. TOC 16001, licence MIT. Code lu : `Settings/Panel.lua`, `Preview.lua`, `Dialog.lua` (début). Aucun code ni image repris ; rien testé en jeu.
- **Fond** : texture de pierre du jeu répétée (`Interface\FrameGeneral\UI-Background-Rock`), réglage actuel « naturelle » (sans teinte), dégradé noir 50 % sur le bas (300 px).
- **Cadre** : atlas `heavybronze-frame-basic` étiré 9 px / 15 px hors fenêtre, deux coins à rivets (`heavybronze-horz-cornerbracket-TL` / `BR`) ; repli sur la bordure d'infobulle si `C_Texture.GetAtlasInfo` ne le connaît pas.
- **Boîtes** : noir 28 à 40 % et bordure maison « FlareUI Thin » (8 px) bronze #A67D45.
- **Contrôles** : art du jeu par atlas (`checkbox-minimal`, `checkmark-minimal`, `common-dropdown-c-button` pour boutons et onglets, `MinimalSliderWithSteppersTemplate`) ; listes : bordure « Thick », dégradé brun, chevron maison.
- **Petits dessins blancs teintés** (`Media/Panel`) : cercle, anneau, ombre douce, rectangle arrondi étiré en neuf tranches (`SetTextureSliceMargins`), chevron, icônes 32 px. Un fichier sert à plusieurs couleurs.
- **Icônes rondes** : masque et anneau des talents (`talents-node-circle-mask` / `-gray`).
- **Police** : Friz Quadrata (la sienne, `CreateFontFamily`), titres jaunes, ombre 1 px.
- **Mise en page** : 1180 × 730, trois colonnes (200 / page / 280), lignes de 36 px, survol arrondi doré à 26 %, sélection à gauche = dégradé horizontal + barre dorée de 3 px, sections repliables.
- **Colonne de droite** : aperçu vivant fait de cadres ordinaires avec des données d'exemple (`PreviewSamples.lua`, environ 1 475 lignes), puis titre, description, astuce.
- **Animations** : éclair doré sur le réglage trouvé par la recherche.
- `FlareUI Thin / Thick / Frames` et `FlareUI Forever` sont toujours nommés dans son code ; `FlareUI_Tour` et `FlareUI_Welcome` aussi (les autres cadres de `KNOWN_UI_FRAMES` pas revérifiés un à un).

### Barres d'infos sur Forever (25 novembre 2026)
Recherche web du 25/11 (voir aussi `docs/etudes/ADDONS-FOREVER.md`, non modifié). Quatre addons absents de cette liste :
- **ForeverInfoBar** : barre avec FPS, latence, royaume, durabilité, sacs, or, XP, horloge, et boutons Recharger l'interface et Réglages. [CurseForge](https://www.curseforge.com/wow/addons/foreverinfobar)
- **Glass Panel** : fine barre « verre » pour Forever, chaque lecture est un plugin (XP, or, sacs, minuteur de combat), barre d'XP et pastille de combat à poser sur l'écran ; affiche « ? » quand le client cache un chiffre. [CurseForge](https://www.curseforge.com/wow/addons/glasspanel)
- **hudcraft** : HUD d'infos léger et modulaire fait pour Forever 1.60.1, sans dépendance. [CurseForge](https://www.curseforge.com/wow/addons/hudcraft)
- **Broker Panels** : panneaux pour sources LibDataBroker ; Retail et Forever pris en charge « dans le développement en cours ». [CurseForge](https://www.curseforge.com/wow/addons/brokerpanels)
- Titan Panel tourne sur Forever (plugin Titan Speed Revived testé sur la bêta 16001) et un site allemand le range parmi les addons importants de Forever.
- Autres idées vues, hors Forever (Retail ou toutes versions) : Broker: Memory (mémoire de chaque addon, avec défilement), Broker_addon_ctrl (activer, désactiver, recharger), Broker_SlashCommands (commandes par addon, clic = insérer dans le chat), Broker: Custom (créer ses blocs en jeu), JulsanityUI DataBars (réglages par texte).
- À retenir : pistage Herbes / Minerais (Ultimate Panel, déjà sur Forever), chrono de combat, boutons Recharger / Réglages, et afficher « ? » plutôt qu'un faux chiffre.
