# Idées pour le futur

Idées notées pour plus tard : elles seront reprises ou pas. Rien ici n'est validé ni prévu à une date.
Les idées faites sont marquées [Fait] avec leur version.

Rangé par thème le 25 octobre 2026 (avant : par date). Dans chaque partie, la date de chaque idée reste dans son titre. Ce qu'on a appris des autres addons, du code de Blizzard et des autres développeurs : `docs/etudes/SOURCES.md`.

- Pistes en cours (12 novembre 2026)
- Règles et décisions
- Nouveaux blocs
- Placement et affichage
- Styles et allure
- Accessibilité et manette
- Traductions
- Code

## Pistes en cours (12 novembre 2026, revues le 14/11)
Pistes notées par Braincell1980 après la 1.3.1 ; aucune n'est choisie ni datée. Chacune renvoie à la partie qui la détaille.
- **Bouton « Tous les blocs » d'un bloc seul ou d'un groupe** : quand un bloc seul ou un groupe est choisi, le bouton « Tous les blocs » a le même décalage avec l'onglet Apparence que la page « Tous les blocs » (corrigée en 1.3.1 : liste grisée et bouton « Ouvrir l'onglet Apparence »). À revoir si Braincell1980 le veut.
- **Manette 2.0 : en pause (14/11)**, on laisse Blizzard peaufiner ; voir « Manette en pause », « Manette (2.0…) », « Manette native de WoW Forever » et « Ce que FlareUI 6.0 apprend pour la manette », dans Accessibilité et manette.
- **Polices d'accessibilité, suite** (1.4 publiée le 14/11 avec six polices) : espacement des lettres seulement si des joueurs le demandent (décision du 14/11) ; `Tessera_Fonts` abandonné ; voir « Polices pour l'accessibilité ».
- **[Fait, 1.5.0, test130, testé en jeu le 14/11] Modernisation des blocs, lot Personnage** (Or, Sacs, Durabilité, XP) ; les autres blocs suivent un par un, voir `docs/etudes/PLAN-modernisation-blocs.md`.
- **[Fait, 1.5.0, test132, validé en jeu le 14/11 (test135 à 137)] Réglages propres des blocs en sections repliables** (Affichage, Infobulle ; maquette A) : voir `docs/etudes/PLAN-modernisation-blocs.md`.
- **Vol et bateaux** : écarté pour le moment (14/11) ; voir « Idées de blocs du 7/11 » pour les autres idées vérifiées avec forever-lint.

## Pistes classées du 24/11 (Sonnet 5.5, rien codé)
Classement fait avec Braincell1980 d'après les notes ; coûts = estimation de Claude ; faisabilité sur Forever = d'après les notes, à confirmer par sonde.
- **1.8 (choisie)** : textes longs qui tiennent ; sélecteur de langue. Voir « Une interface qui s'adapte » et « Choisir la langue de Tessera » plus bas.
- **Pistes (sans version)** : listes au survol Quêtes et Réputations (puis Monnaies, Instances) ; blocs à clic Ensembles d'équipement, Titres (fonctions vues le 10/11, pas d'échange d'équipement en combat ; **Difficulté retirée le 25/11** : Forever n'a pas de difficulté de donjon ou de raid à changer, dit par Braincell1980) ; nouveaux blocs chrono de combat, file d'attente, calendrier (forever-lint OK le 7/11).
- **Petit plus (idée du 25/11, pas choisi)** : Braincell1980 veut « un petit plus » et n'a pas tranché. Candidats, du plus sûr au plus à sonder : **Pistage** (bascule Herbes / Minerais, déjà faite par Ultimate Panel sur Forever ; liste au survol comme le Volume ; recommandé par Claude), **chrono de combat** (Glass Panel l'a ; déjà cité ci-dessus), boutons **Recharger / Réglages** (ForeverInfoBar), blocs **Note** (déjà « Bloc-notes » dans les idées du 10/11) et **Compteur** (clic +1, clic droit −1), **liste des addons les plus gourmands** au survol du bloc Mémoire (Broker: Memory ; à sonder), **Titres** et **Ensembles d'équipement** (à sonder : aucun concurrent Forever trouvé qui les fasse). Sonde prête : `/tes debug extras` (Tessera-dev, `ExtrasProbe.lua`), à mettre dans le prochain zip ; retirer d'abord sa partie Difficulté.
- **2.0** : échelle pixel perfect (risque élevé : nouveau champ de profil, T2) ; accessibilité, suite (alertes sonores à sonder, lecture vocale : API inconnue sur Forever, formes en plus des couleurs à vérifier dans le code ; avis de joueurs d'abord) ; Alts et Timers (nouvelles données de compte, en ajout seulement).
- **Sans priorité** : « Montre-moi » élargi ; LibDBIcon pour SexyMap (« bof » le 24/10).
- **Silence des joueurs (24/11)** : la dernière version compte environ 111 téléchargements, sans commentaire, sans retour, sans demande (dit par Braincell1980). Ce silence ne prouve ni la satisfaction ni le contraire. Piste : une question précise aux joueurs (CurseForge, Discord) avant la 2.0, pour ne pas bâtir sur les seules idées de Braincell1980 et de Claude. Garde-fou : plus de 50 blocs, chaque ajout coûte quatre langues.

## Revue des blocs (19 novembre 2026, Sonnet 5.5)
Relevé d'après le journal des versions et le code (`Blocks/Modules*.lua`). **Remis à zéro le 21/11 (Braincell1980) : aucun lot de blocs n'est planifié ; il choisira au cas par cas les blocs à retoucher.** Ce qui suit sont des idées, pas un plan. Pistes déjà discutées (20/11, non codées) : FPS, cases d'infobulle seulement (le texte du bloc resterait le FPS actuel) ; Munitions, sonder d'abord si Forever donne la réserve des sacs ; Latence, Temps joué, Pierre de foyer, Honneur, Familier : voir les lignes plus bas. Talents et Héritage sont faits (1.7.0).
- **Modifiés récemment (1.5.0 à 1.7.0)** : Or, Sacs, Durabilité, XP (lot Personnage, 1.5.0 ; Durabilité : objets des sacs en 1.6.3, coût par réputation abandonné) ; Guilde, Amis, Groupe, Chuchotements (listes au survol 1.6.0, nom de guilde 1.6.1) ; Quêtes, Réputation, Monnaies, Objectif, XP par heure, Composants ; Mémoire, Instances, Niveau d'objet, Stats, Enchantement d'arme, Buffs longs ; Streamer (1.6.1).
- **Modifiés plus tôt** : Compétences (1.2.0), Camping et Corps (1.3.0).
- **Pas touchés depuis leur création** : FPS, Latence, Volume, Temps joué, Heure, Heure serveur, Date, Coordonnées, Zone, Sous-zone, Pierre de foyer, Vitesse, Régénération, Talents, Repos, Familier, Courrier, Butin, Honneur, Legacy, Compréhension, Munitions, Or de la session, menu du jeu.
- **Correctif à faire (mode streamer, `main`)** : l'infobulle des Sacs (valeur du butin gris) et celle de Durabilité (coût de réparation, et les lignes par réputation de la 1.7.0) ne sont pas masquées par le mode streamer, alors que l'aide dit que ces montants s'affichent en `***`. Le texte du bloc, lui, l'est. Réglage du joueur : la case « Cacher ton or » du bloc Streamer existe déjà (`streamerGold`) ; à trancher : s'en servir, ou ajouter une case à part pour ces deux infobulles.
- **Infobulles à cases, comme les blocs du lot Personnage** : FPS (maintenant, moyenne, min, max, limite, résolution), Latence (domicile, monde, débit entrant et sortant), Temps joué (session, niveau, total), Pierre de foyer (lieu, temps de recharge), Familier, Honneur, Legacy.
- **Pierre de foyer** (aucun réglage aujourd'hui) : choisir ce que le bloc écrit (lieu, temps de recharge, ou les deux).
- **Familier** (aucun réglage) : choisir ce que le bloc écrit (humeur, bonus de dégâts).
- **Munitions** (aucun réglage ; l'infobulle ne montre que la pile équipée) : ajouter les munitions en réserve dans les sacs, si le jeu les donne (à vérifier).
- **Talents** (aucun réglage ; ne montre que les points libres) : points dépensés par arbre, si l'API de Forever le permet (à vérifier avec `forever_api_check.py`).
- **Volume** (remarque de Braincell1980, 19/11 : les brokers de volume populaires offrent beaucoup de réglages) : aujourd'hui canal affiché, infobulle des cinq canaux, clic = couper le son, molette = canal choisi. Pistes : changer de périphérique de sortie (`Sound_GameSystem_GetNumOutputDrivers`, `GetOutputDriverNameByIndex`, `RestartSoundSystem` : présents dans la liste d'API de Forever, à tester en jeu), une liste au survol pour régler et couper chaque canal (musique, effets, ambiance, dialogues). Ce sont les réglages du jeu, rendus accessibles depuis le bloc, pas recodés. **Idée du 25/11 :** (1) chaque canal réglable dans l'infobulle, cliquable comme les listes de Guilde et d'Amis (même présentation) ; (2) deux ou trois réglages prédéfinis que le joueur nomme (« mode solo », « mode stream », « mode discret »), personnalisables, changés facilement depuis le bloc. **[Fait, 1.9.0 sur `next`, testé en jeu le 25/11, pas publié]** Cadré et codé le 25/11 (Sonnet 5.5) : liste cliquable au survol (réglage « Le survol affiche », liste par défaut, décision de Braincell1980), clic sur une barre ou molette par canal, bouton « Couper tout le son » ; jusqu'à 4 préréglages nommés (14 caractères) en boutons, stockés pour le compte (`TesseraDB.volumePresets`, hors profils, donc pas de gate 2), qui gardent les 5 volumes, l'état du son coupé et la sortie audio ; « Enregistrer les volumes actuels » tant qu'un emplacement est libre ; création, nom et suppression aussi dans les réglages du bloc ; choix de la sortie audio (menu, seulement s'il y en a plusieurs ; l'entrée « Aucun » du jeu est écartée comme dans les options de son) ; « Clic sur le bloc » (couper ou préréglage suivant) ; « Texte du bloc » (volume, nom + volume, nom). Accessibilité : comme la liste de guilde (souris, Maj + clic en secours), tout est faisable depuis les réglages ; pas de navigation clavier ni manette dans les listes (à construire une fois pour toutes les listes, voir « Accessibilité et manette »). **Pas fait :** « autres réglages du jeu » (jamais défini).
- **Legacy (Héritage)** (question de Braincell1980, 20/11) : pas de « Masquer si vide » (pas de `isEmpty`). Le bloc montre le niveau de renom du Legacy (points gagnés au total, récompenses atteintes à des paliers), pas des points à dépenser. Le jeu a bien des points à dépenser : l'arbre d'Héritage (« Legacy Tree », onglets Aventure, Métiers, Abondance) et les textes `LEGACY_POINTS_AVAILABLE` (« Points disponibles : %s »), `LEGACY_POINTS_CURR_MAX` (« Points d'héritage %d / %d »), `LEGACY_POINTS_SEASONAL_CAP` (plafond saisonnier), d'après BlizzardInterfaceResources (branche forever ; noms seulement, pas le code). Idée (Braincell1980) : le bloc pourrait montrer les points disponibles. Fonction qui les donne inconnue (sans doute `C_Traits`) : la trouver avec une sonde dans Tessera-dev. Revu le 20/11 avec Braincell1980 (voir A-REPRENDRE) : texte « Points disponibles », infobulle points disponibles et « X / Y », une case par partie, « Masquer si vide » = aucun point à dépenser, nom français « Héritage ». Plafond de saison : s'il existe dans le jeu, le lire dans le code mais ne pas l'afficher (on ne sait pas si Forever aura des saisons ; décision de Braincell1980, 20/11).
- **Régénération de vie** (piste du 20/11) : le wiki liste `GetHealthRegen` parmi les ajouts de l'API de Forever au patch 1.60.1 (Patch 1.60.1, API changes). Avant, le jeu ne donnait que la mana (rc4). À confirmer par une sonde en jeu avant de toucher au bloc Régénération ; rien de décidé.
- **Peu à gagner** : Courrier (le jeu ne donne que trois expéditeurs), Heure et Heure serveur (ont déjà source, 12/24 h, secondes), Vitesse.

## Règles et décisions

### Bilan du 24 octobre 2026 : bon, bof, non

Fait avec Braincell1980 après la review du code (22/10), les sondes de l'API de Forever, l'étude des modules (`docs/etudes/PLAN-modules.md`) et celle des bibliothèques. Décision : les versions après la 1.0 servent d'abord à corriger, nettoyer et optimiser (feuille de route dans A-REPRENDRE).

**Bon**
- Profils allégés, faits maison : à la déconnexion, retirer les réglages égaux à leur valeur par défaut ; au chargement, `PrepareProfile` les remet déjà. Environ 200 Ko par profil aujourd'hui en mémoire Lua (mesuré dans le simulateur), tous les profils chargés au lancement.
- Étapes de conversion des sauvegardes rangées dans la base (`sv.dbVersion`), jamais dans un module à part : un joueur peut sauter plusieurs versions.
- Pas de cadres de blocs en mode DataBroker (aujourd'hui créés puis cachés : 61 avec le Chemin de ronde).
- Catalogue des blocs et blocs « fantômes » : utiles même sans modules (un profil Forever ouvert ailleurs).
- Camping : filtrer `UNIT_AURA` sur le joueur.
- Mode placement plus rapide : caches de groupes, étiquettes non recalculées verrouillé, rechargement des styles regroupé au lancement.
- Changelog plus léger en jeu (54 Ko en mémoire, cinq fois le module Forever) : à partir de la 1.0.0, l'historique des rc sur GitHub.
- Petits bugs de la review (voir `docs/archive/HISTORIQUE-1.0-1.3.md`).
- Améliorations des blocs vues dans la sonde : Compréhension par numéro et sa description, honneur d'hier, durabilité dans les sacs (à sonder une fois).
- Audit de l'API avec la doc de Forever.
- Bloc « Batterie de la manette » (`C_GamePad.GetPowerLevel`), à sonder, pour la 2.0.
- Les 4 nouveaux blocs (Corps fait dans la 1.1.0 ; DPS, Mode de jeu et Météo abandonnés le 6/11) ; la disposition « Portable » après la 2.0.

**Bof**
- Modules par catégorie : environ 2 à 3 % de mémoire en moins ; vrais atouts : listes plus courtes, code rangé. À décider (plan prêt).
- LibSerialize + LibDeflate (exports compressés, environ 1,5-2 Ko au lieu de 5-7) : seulement si les joueurs partagent beaucoup de profils sur Discord.
- LibDBIcon : petit gain, Tessera a déjà son bouton.
- [Fait, 1.5.1] `collectgarbage` au verrouillage : le nettoyage se fait maintenant par petits pas (`CleanMemorySoon`), le micro-arrêt a disparu (validé en jeu le 15/11).
- Retirer le code des anciennes versions de test (copies du mode Édition, assistant de captures) : propre, presque personne concerné.
- Version Retail : écartée le 21/10.

**Non**
- L'affichage des blocs en module séparé : gros chantier pour environ 0,1 Mo.
- AceDB : les profils faits maison donnent l'essentiel sans toucher au système de profils.
- AceConfig / AceGUI : perdrait la fenêtre d'options stylée et le travail prévu pour la manette et l'accessibilité.
- LibSharedMedia embarquée : Tessera l'utilise déjà quand un autre addon la charge.
- Bloc Batterie (de l'ordinateur) : impossible, les addons n'ont pas accès au système.
- Événements du monde, saison JcJ : coupés sur Forever, seulement si Blizzard les active.
- Compteur de dégâts complet (classement du groupe) : non ; même le DPS du joueur a été retiré (chiffres secrets en combat).
- Rouvrir le moteur des rangées : seulement si des joueurs le réclament (`archive/refonte-rangees` du dépôt privé Tessera-dev).

Licences à vérifier avant d'embarquer une bibliothèque (Ace3, LibDeflate en zlib et LibSerialize en MIT semblent compatibles avec la licence MIT de Tessera, sans vérification).

### Blocs : de base ou propres à Forever, sinon DataBroker (24 octobre 2026)

Décision de Braincell1980 : ne pas coder (et déboguer) des blocs spécialisés qu'un autre addon fait mieux. Un nouveau bloc est **de base** ou **propre à Forever** ; sinon on cherche un addon avec un objet DataBroker, on le teste, et on l'ajoute à la liste des addons compatibles. Blocs gelés : Instances, Chuchotements. Liste vivante et constat (aucune barre d'infos dans les recommandations Forever, concurrent The Forever Panel) : `docs/etudes/ADDONS-FOREVER.md`. À faire : `/tes debug broker` (Tessera-dev), liste « testés et compatibles » dans le README et les descriptions ; proposer un objet DataBroker aux auteurs plutôt que lire l'intérieur de leurs addons.

### Pour faire de Tessera la référence des blocs d'infos (24 octobre 2026)

Moins de fonctions en plus, plus de confiance et moins d'effort pour l'adopter.
- **Bloc « Farm »** : suivre un objet récolté, avec objectif, rythme et temps restant, et un panneau épinglé en direct (à généraliser à tous les blocs). Étude complète : `docs/etudes/PLAN-bloc-farm.md` (1.2).
- **Importer depuis un autre addon** : « Reprendre ma barre de Titan Panel / ChocolateBar / datatexts d'ElvUI » recrée les mêmes blocs aux mêmes places. Inconnu : leur format de sauvegarde ; l'addon doit être installé pour être lu. À étudier, pas à promettre.
- **Plus de conditions d'affichage** (écarté le 14/11 par Braincell1980 : en combat et hors combat suffisent) : aujourd'hui en combat et en instance (et le profil automatique donjon / raid). En plus : en ville ou au repos, en groupe, sur une monture, au niveau maximum (masquer l'XP tout seul).
- **Galerie de dispositions** : une page (wiki GitHub ou CurseForge) où les joueurs postent leur texte d'export avec une capture. Vérifier si Wago.io accepte les textes de Tessera.
- La fiabilité (zéro erreur, peu de mémoire) est l'argument principal : c'est la 1.1. Publier ensuite des chiffres mesurés dans la description.
- À éviter : courir après le nombre de blocs.

### Inclusivité (24 octobre 2026)

Que personne ne se sente oublié, au-delà de l'accessibilité. Règle ajoutée dans CLAUDE.md pour les textes et le genre du personnage.
- Textes français : s'adresser au joueur directement, mots épicènes ; ni « (e) » ni point médian (mal lus par les lecteurs d'écran). Vérifié le 24 octobre : aucun dans `Locales/frFR.lua`.
- Genre du personnage : aujourd'hui Tessera ne lit la classe que pour sa couleur. Un futur bloc qui affiche une classe ou une race prend le nom accordé fourni par le jeu.
- Petites configurations (vieux PC, portables, consoles portables) : garder Tessera léger, voir la 1.1.
- Débutants : réglages par défaut qui marchent seuls, aide sans jargon (visite guidée, bloc « Session »).
- Habitudes régionales : heure 12 h / 24 h et formats de date déjà là ; vérifier que les réinitialisations s'affichent à l'heure locale.
- Une main, main gauche : manette (2.0), blocs placés de chaque côté de l'écran.
- Couleurs : rouge = perte et vert = gain ne valent pas partout ; les formes en plus des couleurs (1.4) règlent ça.
- À éviter : options « drapeaux » ou thèmes ajoutés pour afficher une valeur. L'inclusivité la plus solide ne se voit pas.
- Fait (25/10, pour la 1.0.0) : mode streamer (noms des autres, rerolls, royaume, nom de guilde et or en ***), option de l'onglet Général, raccourci clavier et bloc Mode streamer. Idées proposées le même jour, pas encore retenues : infobulles qui expliquent le jargon pour les débutants, alertes jamais seulement sonores, disposition « Grand confort », textes alternatifs sur les images des pages.
- Règle de Braincell1980 (25/10) : Tessera reste gratuit et open source, libre d'utilisation et de modification. Jamais de version premium, de fonction réservée aux donateurs ni de contenu payant. Un lien « offre-moi un café », sans contrepartie, reste possible un jour (pas une priorité), seulement sur la page CurseForge : les règles de Blizzard interdisent de demander des dons dans le jeu.

### Bouton de la minicarte (retour de ReiceG, CurseForge, 21 novembre 2026)
Il demande une option pour retirer le bouton de la minicarte, et dit que SexyMap ne voit pas ce bouton. L'option existe depuis la 1.0.0 : case « Afficher le bouton de la minicarte » (onglet « Placement et général », section Minicarte) et commande `/tessera minimap` ; il a trouvé la commande seul. Piste pour SexyMap : Tessera dessine son propre bouton (`TesseraMinimapButton`, `Core/Core.lua`) et n'utilise pas LibDBIcon, ce qui explique probablement qu'il ne le voie pas (non testé avec SexyMap). Rien de décidé : l'enregistrer aussi par LibDBIcon demanderait la bibliothèque, classée « bof » le 24/10.

## Nouveaux blocs

### Nouveaux blocs grâce à la doc de l'API de WoW Forever (22 octobre 2026, validé pour la 1.1)

Source : la référence de l'API du client WoW Forever publiée par Atraeau (https://atraeau.github.io/WoW-Addons/, dépôt `Atraeau/WoW-Addons`, fichier `types/WowForeverAPI.lua`, build 70170). Elle liste ce qui existe dans le client (basé sur Midnight : housing, Gouffres, Mythique+... y sont aussi, sans rapport avec Forever) ; ce qui marche vraiment a été vérifié en jeu le 22/10 avec `/tes debug forever` et `/tes debug dps` (test43 et test44, dépôt privé).

Blocs validés par Braincell1980 pour la 1.1 :
- **DPS** (`C_DamageMeter`, actif sur Forever) : tes dégâts seulement (`GetCombatSessionSourceFromType` avec `UnitGUID("player")`). En combat les valeurs sont secrètes : le jeu laisse les afficher telles quelles (`SetText`), sans calcul ni texte collé (vu en jeu : « 475 », « 28 ») ; après le combat elles se lisent : DPS = dégâts / `GetSessionDurationSeconds` (vu : 7 DPS, 483 en 67 s). Le nom du bloc passe par l'icône ou un texte à part ; couleurs de seuil seulement hors combat. À essayer : le type `Enum.DamageMeterType.Dps` (1), peut-être affichable en direct.
  - Infobulle du bloc DPS : durée du combat en cours et plus long combat de la session (`GetSessionDurationSeconds`), comme le faisait StatBlock_TimeInFight de Funkeh (comparaison avec les plugins StatBlock, 25/10 : Tessera couvre déjà tous les autres sauf DPS et DPS de raid, ce dernier écarté).
- **Corps** (`C_DeathInfo.GetCorpseMapPosition(mapID)`) : en fantôme, distance et direction du corps (vu : 0,491 ; 0,561) ; bloc caché une fois ressuscité ; clic : repère sur la carte.
- **Mode de jeu : abandonné le 6/11** (le jeu ne donne pas le type de royaume PvE/PvP/RP aux addons ; Braincell1980 a retiré le bloc). Ancienne note : (`C_GameRules` : `IsHardcoreActive`, `IsSelfFoundAllowed`, `IsStandard`, `GetActiveGameMode`) : Standard vu en jeu ; à revérifier sur un royaume Hardcore.
- **Météo : retirée le 6/11** (Braincell1980 : « ça sert à rien »). Ancienne note : (`C_Weather.GetCurrentWeather` : type Clair, Pluie, Neige, Tempête de sable, Divers ; intensité) : gadget.

Améliorations notées :
- **Compréhension** : `C_SkillInfo.GetSkillLineInfoByID(3012)` au lieu de parcourir la liste (marche même catégorie repliée) ; sa `description` pour l'infobulle.
- **Durabilité** : `C_Container.GetContainerItemDurability` pour les pièces rangées dans les sacs (pas encore testé : aucune pièce dans les sacs).
- **Honneur** : `GetPVPYesterdayStats`, `C_PvP.CanDisplayHonorableKills` (présents, tout à 0 au moment du test).
- **Audit** : ajouter `WowForeverAPI.lua` à `tools/api_audit.py` pour qu'il connaisse les fonctions propres à Forever.

Pas sur Forever pour l'instant : événements du monde (`C_EventScheduler.CanShowEvents` = false), saison JcJ (0 s). Principe retenu : un bloc peut attendre dans l'addon et n'apparaître que le jour où Blizzard active sa fonction (comme les blocs qui ne s'enregistrent que si le jeu a leurs fonctions).

### Plusieurs blocs Objectif et objectif de rang PvP (4 décembre 2026, Sonnet 5.5, rien codé)
Origine : un message Reddit (pas adressé à Tessera) d'un joueur qui veut une barre d'XP vers le niveau 60, une barre d'or vers un objectif (1250 po) et une barre de rang PvP. Braincell1980 : « ce serait pas mal qu'on puisse le faire (ainsi que plusieurs blocs objectif) ». Idées, rien de décidé.
- **Déjà possible** : le bloc Objectif (`goal`, `Blocks/ModulesProgress.lua`) a les types Or, Niveau (progression par niveaux, pas par XP brute), Objet et Monnaie.
- **Plusieurs objectifs** : aujourd'hui une seule clé `goal`. Modèle existant : les espaces `spacer:<n>` (`Core/Core.lua`) et les boutons « Ajouter un bloc lanceur / DataBroker ». Il faudrait « Ajouter un objectif » avec un nom par objectif (liste, recherche, aide). Taille moyenne ; contrôle des anciens profils (skill `tessera-gate2`).
- **Rang PvP** : aucun accès au rang dans le code (le bloc Honneur lit l'honneur comme une monnaie). On ignore si Forever expose un rang. Faire d'abord une sonde en jeu ; à défaut, tester le type Monnaie avec l'honneur.
- **À surveiller** : une seule demande ; comparer avec le chantier des options avant de le placer en tête.

### Bloc « Session » pour ceux qui jouent peu (24 octobre 2026)

Idée de Braincell1980 : WoW Forever va attirer beaucoup de joueurs de 35 ans et plus, avec peu de temps de jeu. Nom neutre (« Session » ou « Soirée de jeu »), pas « gamer dad ».
- Déjà dans Tessera, mais éparpillé : temps de la session (infobulle seulement), temps joué total, XP de repos, compteurs de réinitialisation, or et XP gagnés pendant la session.
- Le bloc : le temps de la session en grand ; l'infobulle « depuis la connexion : +XP, +or, niveaux ».
- « Où j'en étais » : une note courte écrite avant la déconnexion, montrée à la connexion suivante.
- « Je m'arrête à 23h » : heure de fin et temps restant. L'horloge de Blizzard a une alarme sur Retail : vérifier en jeu si elle existe sur Forever avant de recoder quoi que ce soit (règle : ne pas refaire ce que le jeu fait déjà).

### Blocs pour une version Retail (21 octobre 2026, pas une priorité)
- À masquer sur Retail : Points d'héritage, Compréhension, Camping, Compétences d'armes, Honneur (version Forever), Munitions, Composants de classe, Secourisme ; Points de talent à refaire (configurations). Un bloc déclare où il existe (Forever, Retail, les deux) ; ailleurs il disparaît des listes, options, « Remplacer par... » et du mode démo, et garde ses réglages.
- Idées de blocs Retail : spécialisation et spé de butin, configuration de talents, or du bataillon, bloc voyage (téléportations, jouets pierre de foyer) : testables sans Midnight. Grande Chambre forte, clé et cote M+, écus de saison, renom, gouffres, concentration de métier : dépendent de la saison, peut-être pas testables sans Midnight.
- Logement (housing) : maison, décorations, quartier.
- 29/10 : Braincell1980 a acheté Midnight : les blocs de saison (clé et cote M+, Grande Chambre forte, écus, renom, gouffres, concentration) et le logement deviennent testables par lui. Plan d'une première version Retail : blocs actuels, blocs Forever cachés, puis spécialisation, or du bataillon, voyage, puis blocs de saison et logement. Toujours après Forever, la 1.1 et l'accessibilité.

## Fenêtre d'options à trier (4 décembre 2026, Sonnet 5.5) : [Fait] dans la 2.1.0 (5/12), aide rangée par tâche dans la 2.2.0
Décision de Braincell1980 : **avant la manette et avant le reste, rationaliser les options** : un nouveau joueur peut se sentir noyé, et tout doit rester à peu de clics. Maquette (rien de codé) : https://claude.ai/artifact/NBVf9eKnr2L2m5j2Eh7pKP
- **Liste de gauche groupée** : MES BLOCS (Blocs, Placement, Dispositions), ALLURE (Style, Groupes et bords), RÉGLAGES (Général, Infobulles, Accessibilité), PARTAGE (Profils, Extensions), AIDE (Aide, À propos). Bouton « Déplacer les blocs » en haut, toujours visible. Ni page d'accueil ni mode Simple / Complet (ils ajoutent des clics).
- **Page d'un bloc : 4 onglets** Contenu, Style, Cadre, Comportement (l'onglet Apparence, trop long, est coupé en deux ; « Seuils et barre » rejoint les alertes).
- **Doublons à régler** : la forme des séparateurs et la ligne entre blocs fusionnés apparaissent deux fois (page d'un bloc, encadrés Style et Séparateurs) ; deux boutons d'import. Hypothèses prises sans réponse : Lanceurs et DataBroker fusionnés en « Extensions », séparateurs réunis dans un encadré Séparateurs.
- **Coûts** : recherche, « Montre-moi », aide et traductions à adapter ; le journal des changements doit lister les nouveaux emplacements. Aucun réglage enregistré ne change.
- **Manette (analyse du 1/12)** : prise en compte seulement dans les confirmations, la galerie des styles et les nouveautés ; rien dans la fenêtre d'options, les listes au survol, le placement. Aucune note d'essai avec une vraie manette : faire d'abord l'essai de 10 minutes (« Gamepad UI (Alpha) »). Une seule fenêtre « Clavier et manette » dans Accessibilité, pas deux.

## Placement et affichage

### Placement simplifié (21 octobre 2026)
- Décidé : le joueur est libre au pixel près ; plus de recentrage automatique ; un bloc masqué garde sa place (rc8).
- 1.1 : déplacer le bloc choisi pixel par pixel (flèches du clavier, flèches à l'écran) et l'agrandir ou le rétrécir.
- À l'étude : option par bloc « quand il se masque : garder sa place / laisser les voisins se resserrer ». Prudence : le resserrement causait la plupart des bugs de placement.
- Cadres d'autres interfaces dans `ns.KNOWN_UI_FRAMES` (ElvUI, EllesmereUI, puis TukUI, GW2 UI...) : aimantation et avertissement de chevauchement, à ajouter seulement après test en jeu.
- Version Forever + Retail : même API (Midnight), modules propres à Forever chargés seulement s'ils existent ; zips de test avec `## Interface: 16001, 120105, 120107`.
- Fait : la bêta des rangées est rangée (branche `archive/refonte-rangees` du dépôt privé Tessera-dev depuis le 25/10) ; ses idées (colonnes de même largeur, alignement par rangée) restent possibles plus tard.

### Remplacement de blocs (14 octobre 2026)

Fait pour la rc5 : croix et flèches sur le bloc survolé en mode placement, liste en deux parties (masqués / affichés), remplacer un espace par un bloc, sujet d'aide dédié.

Pistes pour après la 1.0.0 :
- remplacer en glissant : poser un bloc sur un autre en tenant Alt prend sa place (sans passer par la liste) ;
- dans la liste, l'aperçu de la valeur de chaque bloc (comme sur les blocs d'exemple), pour choisir sans essayer ;
- « blocs suggérés » en haut de la liste selon la classe et le niveau (munitions pour un chasseur, composants pour un mage...).

### Cadres décoratifs autour d'un groupe (11 octobre 2026)

Idée de Braincell1980 : permettre au joueur d'entourer un groupe de blocs d'un cadre plus graphique qu'une simple bordure.

Pistes possibles :

- **Cadres ornés** : coins sculptés, motifs (pierre, bois, métal doré, style parchemin, style « tablette de mosaïque »), dessinés par-dessus la bordure du groupe. Les coins restent de taille fixe et les côtés se répètent, pour s'adapter à n'importe quelle taille de groupe.
- **Éléments décoratifs** accrochés au cadre : petite gargouille ou gryphon sur un coin, blason, cristal, chaîne qui pend… placés sur un coin ou au milieu d'un côté, au choix.
- **Titre de groupe** : un bandeau ou une plaque avec un nom (« Économie », « Social »…) posé sur le bord du cadre.
- **Fond de groupe** : texture derrière tout le groupe (parchemin, pierre, cuir), au lieu de la couleur unie de chaque bloc.
- **Assorti aux styles** : cadres prévus pour aller avec FlareUI, ElvUI, Blizzard… et un cadre « mosaïque » propre à Tessera.

Points à étudier le moment venu :

- **Images** : les cadres doivent être des textures libres de droits, ou créées pour Tessera (pas d'images reprises d'autres jeux ou addons). LibSharedMedia pourrait servir pour les textures fournies par d'autres addons.
- **Comportement** : le cadre suit le groupe (déplacement, blocs ajoutés ou retirés), ne bloque pas les clics, et reste sous le plan d'affichage des blocs.
- **Groupes collés aux bords** : pas de cadre du côté de l'écran, comme pour la bordure.
- **Réglages** : choix du cadre, de sa couleur, de sa taille, des éléments décoratifs, par groupe (dans l'onglet Apparence).
- **Performance** : rester léger (quelques textures par groupe, pas d'animation coûteuse).

### Affichage des valeurs (14 octobre 2026)

- [Fait, rc5] Or (icônes ou lettres, or et argent, arrondi, séparateur), sacs, XP, durabilité, FPS, latence, secondes, coordonnées, amis, guilde, réputation : sous-onglet Texte, « Valeur affichée ».

### Mode démo (14 octobre 2026)

- [Fait, rc5] Tous les blocs par catégorie, valeurs d'exemple, sélecteur de styles, interface du jeu masquable.
- [Fait, rc6] « Styles mélangés » : après les styles, chaque colonne dans son propre style (4 étapes).
- Pistes : bouton « capture » qui masque aussi le bandeau ; choisir les catégories affichées ; style par groupe pour les joueurs (menu Alt + clic droit, à côté de « Apparence du groupe »), après la 1.0.0.

### Disposition « Portable » : Steam Deck, ROG Ally et autres consoles portables (24 octobre 2026)

Idée de Braincell1980, à faire **après la refonte « Accessibilité » (1.3) et « Manette » (2.0)**, dont elle reprend les briques. Depuis la pause de la manette (14/11), elle ne viendra que si la manette reprend.
- Sur ces machines (1280×800, ou 720p/800p sur l'Ally), la place à l'écran n'est pas le souci : WoW met son interface à l'échelle (à 800p, elle fait à peu près la taille d'un écran 1366×768). Le souci, c'est la **taille physique** : sur 7 pouces, un texte en 12 devient minuscule.
- Une disposition toute prête : une seule barre, peu de blocs (or, sacs, durabilité, FPS, latence, heure), texte en 14-16, blocs plus hauts (faciles à viser au tactile ou au pavé), infobulles agrandies.
- Pas de bloc Batterie : les addons tournent dans un bac à sable sans accès au système, et l'API de Forever n'a aucune fonction de batterie (vérifié le 24/10). L'overlay de Steam l'affiche déjà.

## Styles et allure

### Styles (14-15 octobre 2026)

- [Fait, rc5] Quatre styles fantasy (Pierre runique, Grimoire, Parchemin, Arcanes) et cinq styles faits des cadres du jeu (Sceau royal, Forgefer, Lame runique, Braise, Sylvestre).
- [Fait, rc5] Styles des interfaces (FlareUI, ElvUI, EllesmereUI) choisissables sans l'addon, en imitation.
- En réserve : « Forge naine » (fer sombre, texte orange braise).
- Styles pour d'autres interfaces (TukUI, GW2 UI, NDui, KkthnxUI, SpartanUI…), en 1.1.
- Style « écran de sélection » (15/10, intéresse Braincell1980 ; pour une prochaine version majeure, gros travail) : le look des écrans avant d'entrer en jeu (choix et création de personnage) : fond brun très sombre, liseré or fin aux coins ouvragés, titres or en Friz Quadrata, valeurs claires. À vérifier d'abord avec une sonde de la version debug (pendant la bêta si possible) : les images de ces écrans sont-elles accessibles à un addon une fois en jeu sur Forever ? Si oui, vraies bordures et vrais coins ; sinon, imitation avec les cadres du jeu (comme Sceau royal).
- Option « icônes en médaillon » (même jour) : icônes rondes cerclées d'or, comme les icônes de faction, race et classe de ces écrans ; pour ce style ou pour tous.
- Formes de blocs (15/10, pour une v2 ou une v3 : évolution technique importante) : 1. coins arrondis et barres « pilule » (les blocs se collent encore) ; 2. lanceurs ronds, icône seule (rejoint les médaillons) ; 3. hexagones en nid d'abeille pour les lanceurs (une vraie mosaïque) ; 4. bannière ou ruban pour les titres de groupe (espaces avec texte). Formes libres (blason, bouclier) écartées : le texte s'y place mal et elles ne s'assemblent pas. À vérifier : découpe d'images (masques) sur Forever ; images dessinées exprès ; zone de clic toujours rectangulaire. Va avec le style « écran de sélection » et les médaillons (une version « look »).

### Look « HD » (15 octobre 2026, à l'étude)

**Décision du 26/11 (Braincell1980, pour la 2.0)** : des blocs plus modernes, toujours fantasy, avec les quatre pistes : netteté HD (bords de 1 vrai pixel, dessins faits en grand, police libre), matière légère (fond teinté un peu transparent, liseré doré ou runique, coins arrondis), séparateurs ornés et icônes rondes avec anneau, un peu de vie (survol qui s'allume, valeurs qui glissent, fine barre de progression ; rien avec « Moins d'animations »). Ce sont de **nouveaux styles** : les 27 styles existants restent tels quels, rien n'est retiré au joueur. Il faut **un autre moyen de choisir le style** que la liste déroulante, qui deviendrait trop longue. Méthode : un aperçu dans Tessera-dev (une même barre en plusieurs versions côte à côte), choix en jeu, puis la vraie version. Rien de codé.
**Aperçu codé le 26/11 (Opus 5.5, zip test230, pas encore vu en jeu)** : `/tes debug looks` dans Tessera-dev (`LooksPreview.lua`, dessins `DevMedia/Looks` faits par `gen_looks_media.py`). Choix de Braincell1980 pour l'aperçu (26/11) : 4 matières (doré, runique bleu, argent, bronze), même dessin HD, liseré différent ; choix du style en **galerie de vignettes** rangées par famille (2.0, fantasy, faits des cadres du jeu, Blizzard, interfaces, simples ; familles proposées, à valider) ; icônes HD de la manette dans un anneau rond ; polices comparées : celle du jeu, Cinzel et Inter (OFL, licences dans `DevMedia/Fonts`). Trois onglets (Barres, Icônes, Choix du style), boutons police, icônes actuelles ou HD, icônes HD teintées ou non, animations, bord arrondi (dessin) ou 1 vrai pixel (coins droits), rapport à copier. Le style actuel n'est pas redessiné dans l'onglet Barres : comparer avec la vraie barre à l'écran (la galerie le marque « actuel »). Pas de test « texte ×2 » : les largeurs sont fixes dans l'aperçu, à faire dans la vraie version. **Rapport en jeu (26/11, build 71139, échelle 0,711 en 1080p, 1 pixel = 1 unité)** : coins arrondis (`SetTextureSliceMargins`) et icônes rondes (`CreateMaskTexture`) présents ; Cinzel et Inter se chargent ; atlas HD tous présents, de 91 × 128 à 128 × 165 (`adventureguide-up`), les curseurs `Cursor_*_128` en 128 × 128. Remarque de Braincell1980 : dans la galerie, les vignettes des 27 styles n'ont qu'un trait de 1 pixel (fond et bord simplifiés) ; la vraie galerie dessinera chaque vignette avec la vraie bordure du style (`ns:ApplySkin`), fait dans test231 (Opus 5.5, 26/11, pas encore vu en jeu). **Choix de Braincell1980 (26/11)** : les 4 matières gardées (doré, runique bleu, argent, bronze) ; police **au choix du joueur** (le style en propose une, le joueur peut la changer ; police proposée par matière, choisie le 26/11 : doré = police du jeu, runique bleu = Cinzel, argent = Inter, bronze = police du jeu ; Cinzel et Inter seront donc livrées avec Tessera, licences OFL dans `Licenses/`) ; bord arrondi **et** bord 1 vrai pixel gardés (donc un réglage pour le joueur) ; icônes : **réglage du joueur pour tous les styles**, les 27 anciens compris (icônes actuelles ou HD de la manette, HD teintées ou non ; décision du 26/11) ; **par défaut : icônes actuelles partout**, rien ne change pour les joueurs actuels. **Vraie version (26/11, Opus 5.5)** : plan en 5 zips et choix suivants dans `docs/A-REPRENDRE.md` ; zip 1 codé (test232). **Démo dans « Quoi de neuf » (27/11, pour la 2.0.0)** : la fenêtre de démarrage montre les 4 nouveaux styles en vrais blocs animés (lueur, valeurs qui glissent, barre fine), avec un bouton pour essayer ; prévue comme zip 6, **codée le 27/11 (test249, Opus 5.5)** : 6 styles arrondis, « Essayer » ouvre la galerie sur le style. **Icônes HD en attente (27/11)** : les dessins du jeu ne vont pas (trop petits, choix trop long) ; idée retenue : dessiner nos propres icônes, puis rallumer l'option (`ns.HD_ICONS_ON`, code prêt). 4e style nommé Airain (27/11 ; « Bronze » est déjà pris par le style FlareUI). Pas de mention « 2.0 » dans les textes du joueur (27/11) ; nom de famille à trouver. Familles de la galerie : celles de l'aperçu, gardées. **Galerie codée le 27/11 (zip 4, test240, Opus 5.5)** : rangée « Nouveaux styles » en tête, Automatique avant tout depuis Style et dispositions ; clic = marquer, puis Appliquer (ou Ce bloc, Son groupe, Tous les blocs).

Souhait de Braincell1980 : un Tessera beaucoup plus HD, même sur Forever (il fait « 2006 » aujourd'hui). Pistes :
1. Lignes nettes au pixel près : bordures de 1 pixel réel calées sur les pixels de l'écran, à toutes les échelles.
2. Images faites pour Tessera, dessinées en grand (256-512 px) : bordures, coins, léger dégradé, ombre douce, lueur au survol.
3. Une police moderne libre de droits (licence OFL) livrée avec Tessera.
4. Icônes : Masque, taille plafonnée à ce qui reste net (voir « Icônes nettes » plus haut).
5. Petites animations : fondu, valeur qui glisse, survol qui s'allume.
Le 20/10 : le jeu contient 37 cadres HD tout faits (`NineSliceLayouts`), visibles dans la galerie `/tes debug hd` des zips de test ; pas encore testée en jeu.
Le 29/10 : Braincell1980 a adoré les cadres de Blizzard sur la fenêtre d'options (styles The War Within et Midnight, 1.0.1). Suite décidée, pour plus tard (1.1) : il choisit dans `/tes debug hd` un cadre par style (Grimoire, Forgefer, Pierre runique, Sceau royal, Lame runique, Braise, Sylvestre, Arcanes ; pas les styles des interfaces) ; faire la « Forge naine » avec un cadre en métal ; l'écran de sélection et les médaillons ensuite.
Méthode proposée : d'abord un nouveau style « HD » (points 1 à 3) à côté des autres, puis étendre ses images aux autres styles s'il plaît. Plutôt en 1.1. Avant de coder : une maquette (même barre, style actuel et style HD côte à côte).

### Style Aurore, pour DaylightUI (12 novembre 2026, demande de Braincell1980 : l'addon gagne en popularité)

- [Fait, 1.4.0, pas testé en jeu] Style Aurore : avec DaylightUI, son API dessine le cadre de chaque bloc ; sans lui, imitation. Voir `docs/etudes/SOURCES.md`, « DaylightUI 1.6.9 ».
- À voir en jeu : blocs fusionnés (contours arrondis à chaque raccord), cadres qui changent de taille, taille du bord de 1 à 4.
- Piste : un style qui reprend aussi l'accent de DaylightUI sur le texte, ou une option « couleur du contour = accent ».
- Biais à garder en tête : « l'addon gagne en popularité » est une impression, pas un chiffre vérifié (téléchargements CurseForge non consultés).

### Laisser le tuto d'une autre interface finir (12 novembre 2026, demande de Braincell1980)

- [Fait, 1.4.0, pas testé en jeu] Si FlareUI, ElvUI, EllesmereUI, GW2 UI ou DaylightUI affiche son installateur ou sa visite au premier lancement, les fenêtres de Tessera (bienvenue, nouveautés, mode DataBroker, proposition de style) attendent sa fermeture, puis s'affichent 2 s après. Noms des fenêtres : `docs/etudes/SOURCES.md`, « Fenêtres de démarrage ». Reporter l'appel entier de la bienvenue (pas seulement l'affichage : elle est marquée vue avant).
- Piste : un style pour GW2 UI (voir SOURCES, licence inconnue : imitation seulement).

### Cadres de Blizzard (16 octobre 2026)

- [Fait, rc6] Tessera ne déplace plus les cadres de Blizzard : blocs devant ou derrière (bouton temporaire en mode placement, question au verrouillage, onglet Apparence).
- [Fait, rc6] Une seule disposition collée en haut, « Chemin de ronde », à la place des dispositions façon système.
- Faire découvrir les boutons utiles (16/10, décidé par Braincell1980, après la sortie, vers une 1.0.5) : la bulle d'aide des tutoriels de Blizzard (le système existe sur Forever), une seule fois, qui pointe le bouton et explique à quoi il sert ; ensuite le bouton « respire » (sa propre surbrillance qui s'allume et s'éteint doucement) jusqu'au premier survol. D'abord pour le bouton devant / derrière du mode Édition ; pistes : celui du bandeau, « Mode démo », les flèches de remplacement. Le halo doré carré essayé dans la test9 est écarté (trop moche).

### Icônes nettes sur les grands écrans (4K) (11 octobre 2026)

Constat de Braincell1980 : en dehors des bordures, ce sont surtout les **icônes** des blocs qui pixelisent sur un grand écran (les icônes du jeu sont souvent en 64 × 64 et deviennent floues une fois agrandies). À travailler dans une version future.

Pistes, par ordre d'intérêt :

- **Prise en charge de Masque** : le joueur habille les icônes de ses blocs avec le skin Masque de son choix (beaucoup existent, dont des skins HD), assorti à ses barres d'action. Tessera n'a aucune image à fournir.
- **Icônes HD du jeu** : le client de Forever est moderne et contient peut-être des versions haute définition de certaines icônes et images (atlas) ; les utiliser quand elles existent. À vérifier en jeu avec une version debug.
- **Ne pas agrandir au-delà du net** : option « icône nette » qui limite la taille de l'icône à ce qui reste propre, et calage sur la grille de pixels de l'écran.
- **26/11 : demandé pour la 2.0 par Braincell1980** (icônes des blocs en HD, avec les nouveaux styles). Fait le 26/11 (test227) : icônes des pages et commandes en 128 px, logo redessiné en 256 px (`tools/gen_logo.py`). Les icônes des blocs sont celles du jeu : à décider entre Masque, icônes HD du jeu et jeu d'icônes propre. Trouvé le 26/11 dans la liste des atlas de Forever (BlizzardInterfaceResources, branche forever) : 36 icônes du menu circulaire de la manette en 90 à 128 px (`gamepad-radial-icon-*` : bags, clock, stopwatch, calendar, guild, social, talents, quests, group, fullmap-up, legacy, chat, character…) et des curseurs en 128 px (`Cursor_Repair_128`, `Cursor_mail_128`, `Cursor_innkeeper_128`…). Sonde `/tes debug iconeshd` (Tessera-dev, `IconProbe.lua`, test229) : galerie bloc par bloc et tailles lues par le jeu. **Résultat en jeu (26/11)** : toutes les icônes actuelles des blocs font 64 × 64, sauf `Interface\MoneyFrame\UI-GoldIcon` (bloc Or) en **16 × 16** ; tous les candidats existent sur Forever, en 89 à 128 px (pas carrés : 91 × 128 pour guild, 127 × 104 pour calendar… à afficher sans les déformer), sauf `charactercreate-customize-speakeronbutton` (38 px, pas HD). Reste à juger leur style en jeu (pensé pour la manette) face aux blocs fantasy.
- **Jeu d'icônes HD propre à Tessera** (dessins originaux, 256 px), pour les blocs de Tessera seulement : échantillon fait le 11 octobre 2026 (`Tessera-apercu-HD.png`, icônes or, sacs, horloge, latence, Compréhension, camping, héritage et cadre « Mosaïque »). Les lanceurs et les blocs DataBroker gardent l'icône de leur addon.
- Format des images à vérifier sur Forever (TGA sûr, PNG à tester).
- 21/10 : le pack non officiel « forever-icons » (github.com/hastecraft/forever-icons) agrandit toutes les icônes du jeu en 256 px ; s'il marche, les icônes des blocs deviennent nettes sans rien changer à Tessera. Pas livrable ni utilisable comme dépendance (icônes de Blizzard) : au mieux une astuce dans la doc, après un test en jeu.

## Accessibilité et manette

### Se démarquer : accessibilité et manette (18 octobre 2026)

Idée de Braincell1980 : que Tessera se démarque en pensant aux joueurs avec un handicap, et à la manette (plutôt pour une 2.0).

#### Accessibilité (par petits morceaux, dès une 1.1 ou 1.2)
Déjà là : couleurs pour daltoniens, contraste renforcé, taille de texte minimale.
- Lecture à voix haute : un raccourci ou un clic fait lire les valeurs par la synthèse vocale du jeu (« Durabilité 34 %, sacs 3 places libres »). Aucune barre d'infos connue ne le fait.
- Alertes sonores : un son distinct pour la durabilité au rouge, les sacs pleins, un courrier.
- Moins de mouvement : une option qui coupe clignotements, fondus et animations.
- Police adaptée à la dyslexie, sous licence libre, livrée avec Tessera.
- Mode simplifié : moins de réglages visibles, blocs plus grands, clics plus tolérants.
- Tout au clavier : chaque action d'un bloc atteignable par un raccourci, pour jouer d'une main.
- Avant de construire : demander l'avis de joueurs concernés (Reddit, Discord) après la 1.0.0.

#### Manette (2.0, après le nettoyage du code de la 1.1)
Le jeu gère les manettes ; FlareUI a déjà un mode manette et un menu radial.
- Naviguer entre les blocs avec la croix directionnelle : un bouton pour cliquer, un autre pour l'infobulle.
- Menu radial : maintenir un bouton ouvre une roue avec ses blocs (sacs, carte, métiers, pierre de foyer), le stick choisit.
- Fenêtre d'options navigable à la manette, avec de grosses cibles (le plus gros du travail).
- Dispositions pensées pour la manette : moins de blocs, plus grands, lisibles de loin.

### Accessibilité : ne pas refaire ce que le jeu fait déjà (24 octobre 2026)

Règle de Braincell1980 : le jeu a déjà ses options d'accessibilité (Réglages de Blizzard). Tessera ne les recode pas : il les **suit** et **indique qu'elles existent**.
- Suivre : l'échelle de l'interface s'applique déjà aux blocs ; le mode daltonien du jeu pourrait choisir tout seul la palette « daltoniens » de Tessera ; la synthèse vocale de Tessera utiliserait la voix, la vitesse et le volume choisis dans le jeu (`C_TTSSettings`, présent dans l'API de Forever).
- Indiquer : dans l'onglet Accessibilité de Tessera, une partie « Réglages du jeu » qui les liste et un bouton qui ouvre la page Accessibilité des Réglages de Blizzard (`C_SettingsUtil.OpenSettingsPanel`, présent dans l'API de Forever).
- Tessera ne fait que ce que le jeu ne fait pas pour ses blocs : formes en plus des couleurs dans les valeurs, polices d'accessibilité, contraste élevé des blocs, moins d'animations dans Tessera, lecture vocale d'un bloc, navigation à la manette dans ses fenêtres.
- À sonder en jeu avant la 1.4 : la liste exacte des options d'accessibilité de WoW Forever. Ce sont surtout des réglages (CVars, par exemple le mode daltonien), absents de la doc de l'API d'Atraeau : impossible de les lister sans le jeu.

### Polices pour l'accessibilité (24 octobre 2026, pour la 1.4)

**Publié le 14/11 dans la 1.4.0** (premier lot, test125) : Atkinson Hyperlegible Next, OpenDyslexic, Luciole, voir `docs/A-REPRENDRE.md`. Lot 2 fait le même jour (test129) : Lexend, Andika, Inclusive Sans. Reste : espacement des lettres. `Tessera_Fonts` abandonné le 14/11 : pas de bibliothèque embarquée pour l'instant ; Tessera enregistre déjà ses polices dans LibSharedMedia quand un autre addon l'a chargé (`ns:ShareFonts`, dans la 1.4.0). Validé en jeu par Braincell1980 le 14/11 : elles apparaissent dans le choix de police de FlareUI. Décision : pas de champ de chemin libre.

Idée de Braincell1980 : donner le choix de polices pensées pour l'accessibilité, et les rendre disponibles pour les autres addons. Licences vérifiées en ligne le 24/10 ; toutes compatibles avec la licence MIT de Tessera (livrées sans modification, avec leur fichier de licence).

| Police | Pour qui | Licence |
|---|---|---|
| OpenDyslexic | Dyslexie (lettres lestées en bas) ; études partagées sur son efficacité, mais appréciée | SIL OFL |
| Atkinson Hyperlegible et Next (2025) | Malvoyance (I, l, 1 et O, 0 bien distincts) ; Braille Institute | SIL OFL 1.1 |
| Luciole | Malvoyance ; projet français (Centre Technique Régional pour la Déficience Visuelle) | CC BY 4.0 (polices de texte) : citer les auteurs (onglet À propos) |
| Lexend | Fluidité de lecture ; plusieurs largeurs (utile pour un réglage d'espacement des lettres) | SIL OFL 1.1 |
| Andika | Lecteurs débutants ; SIL International | SIL OFL 1.1 (noms « Andika » et « SIL » réservés) |
| Inclusive Sans | Lisibilité générale | SIL OFL 1.1 |

À éviter : Dyslexie et Read Regular (payantes), Tiresias (GPL).

- Partage avec les autres addons : les enregistrer dans LibSharedMedia (elles apparaissent alors dans ElvUI, Details, WeakAuras, FlareUI...). Soit Tessera les enregistre quand LibSharedMedia est présent, soit un petit addon `Tessera_Fonts` dans le même zip emporte LibSharedMedia (rejoint `docs/etudes/PLAN-modules.md`). Licence de LibSharedMedia à vérifier avant de l'embarquer.
- À vérifier en jeu : WoW lit les TTF de façon sûre (prendre les versions fixes des polices variables, Lexend et Inclusive Sans) ; couverture du russe police par police ; coréen et chinois : police du jeu.
- Zip : environ 1 à 2 Mo de plus pour les styles normal et gras des 6 polices ; aucun coût en mémoire Lua (le jeu charge une police seulement si elle sert).
- Avec la règle de la 1.3 : la fenêtre d'options doit rester lisible avec chacune de ces polices (largeurs différentes : OpenDyslexic et Lexend sont larges).

### Manette native de WoW Forever (25 octobre 2026) : bâtir dessus, pas à côté

Forever a une prise en charge native de la manette (annoncée à la BlizzCon, « alpha » en septembre) : menus en cercle, barres d'action propres à la manette, modificateurs sur les gâchettes. Dans le code de Blizzard pour Forever : `Blizzard_Gamepad`, `Blizzard_GamepadActionBars` (chargés seulement sur Forever, « camelot »), `Blizzard_GamepadSmartNavigation` (curseur qui saute de bouton en bouton dans les fenêtres), `Blizzard_GamepadSharedUtility` (invites de boutons, dialogues). Le Mode Édition garde une disposition séparée pour la manette (notes de l'API 1.60.1).
- Règle « ne pas refaire ce que le jeu fait » : la 2.0 de Tessera s'appuie sur cette navigation au lieu de recoder la sienne. ConsolePort n'est plus le modèle.
- À étudier avant la 2.0 : une fenêtre d'addon peut-elle entrer dans la navigation de Blizzard (`SmartNavigationMixin:GetPanelInfo`, groupes de boutons) ? Les menus en cercle de Blizzard sont-ils réutilisables pour le menu rapide d'un bloc ? Les dispositions de Tessera doivent-elles suivre la disposition « manette » du Mode Édition ?

### Ce que FlareUI 6.0 apprend pour la manette (11 novembre 2026, lu par Opus 5.5)
Lu dans FlareUI 6.0.1 (MIT). Ces trois fichiers existaient déjà en 5.1.2 : GamepadMode.lua est identique, PadNav.lua n'a que 4 lignes changées, RadialMenu.lua 123.
- **Attention, contredit la section précédente** : `Settings/PadNav.lua` n'utilise pas la SmartNavigation de Blizzard. D'après son commentaire, un clic de manette qui lance du code d'addon dans cette navigation fige le client. FlareUI prend les boutons de la manette avec son propre cadre d'écoute (`EnableGamePadButton`, `OnGamePadButtonDown` / `Up`) tant que sa fenêtre est ouverte. Pour la 2.0 : essayer la SmartNavigation en jeu avant de bâtir dessus ; sinon, faire comme FlareUI.
- Son plan des touches : croix = d'un réglage à l'autre selon leur place à l'écran (maintenue : répète) ; A = clic, et sur une liste ou un pas à pas, A « saisit » le réglage (en or), gauche / droite le change, A ou B le lâche ; B = ferme (lâche d'abord) ; LB / RB = onglets de la page, LT / RT = pages ; X / Y = actions du réglage. Les boutons sont trouvés en dessinant la fenêtre : aucune liste à tenir. Un réglage peut dire `padSkip`, `padActivate()`, `padCycle(delta)`, `padMove(delta)`. Pour Tessera : `ns.optionRows` (`Activate`, `Step(dir)`) va déjà dans ce sens.
- Pause de la navigation pendant une boîte de dialogue, la saisie d'une touche, et en combat (on ne peut pas changer l'écoute des boutons en combat).
- `GamepadMode.lua` : bascule le CVar `InputDeviceInterfaceStyle` (recharge l'interface). FlareUI le propose au premier appui sur la manette si on joue au clavier et à la souris (une fois par session, jamais en combat). Il gère aussi les noms des touches de la manette et les vibrations (`C_GamePad.SetVibration`, seulement si la manette sert, `GAME_PAD_ACTIVE_CHANGED`). Pour Tessera : ne pas recoder la bascule (le jeu et FlareUI la font), juste suivre l'appareil actif.
- `Modules/RadialMenu.lua` : maintenir la touche, viser, relâcher pour lancer ; marche en combat. La roue n'est qu'un dessin : un seul `SecureActionButton` lance l'action, et un bout de code sécurisé choisit le bouton avec le même calcul. Pour Tessera : un menu radial des blocs devrait passer par un bouton sécurisé si une action doit marcher en combat (pierre de foyer, montures).

### Manette en pause (14 novembre 2026, Sonnet 5.5)
Décision de Braincell1980 : la manette 2.0 attend que Blizzard peaufine la sienne. Il cherchait une remarque de Malkkav (FlareUI) disant que le mode manette de base gêne l'accès aux addons ; le message n'a pas été retrouvé, ce qui suit est ce qu'on a pu vérifier.
- Blizzard parle d'une manette « en bêta » avec des améliorations prévues ; le réglage en jeu porte « Gamepad UI (Alpha) ». Un guide note que certains menus demandent encore la souris. Sources : `docs/etudes/SOURCES.md`, 14/11.
- Risque de gel : FlareUI écoute la manette avec son propre cadre (voir plus haut) ; l'addon Easy Controller Forever dit aussi n'écrire jamais dans le chat et se couper en combat pour éviter blocages et gels.
- Il existe déjà des addons de manette pour Forever (Controller Forever, Easy Controller Forever).
- Déduction non vérifiée : FlareUI renvoie vers `/fui` pour ses réglages en mode manette, donc l'interface manette ne mène pas d'elle-même aux fenêtres d'addons.
- Pour reprendre : test de 10 minutes en jeu avec « Gamepad UI (Alpha) » (la fenêtre d'options de Tessera s'ouvre-t-elle et se manie-t-elle à la manette ?), puis relire les notes de Blizzard.

## Traductions

### Traduire nous-mêmes plus de langues (25 octobre 2026, à faire après la 1.0.0)

Décidé avec Braincell1980 :
- **Termes du jeu** : prendre les textes officiels de Blizzard (liste de Ketho, branche `forever`, `Resources/GlobalStrings/*.lua`, 11 langues) pour le vocabulaire : noms des blocs, mots courants. Là où un texte de Blizzard correspond exactement, Tessera peut même le lire en jeu (zéro traduction). Attention aux abréviations de Blizzard (« Репут. » en russe).
- **Phrases** (aide, infobulles, environ 1 000 textes) : traduites par Claude avec ce vocabulaire. Allemand, espagnol, portugais, russe d'abord, puis italien ; chinois et coréen seulement avec un relecteur natif.
- (dépassé depuis la 1.1.0 : toutes les langues sont dans le dépôt) **Pas dans le dépôt** (ancienne règle) : Claude génère un fichier `.lua` par langue au format de `docs/localization/`, l'envoie à Braincell1980, qui l'**importe à la main** dans l'outil de traduction de CurseForge. Les traducteurs restent libres de tout corriger. Vérifier d'abord sur CurseForge qu'aucun traducteur n'a déjà commencé une langue : ne jamais écraser son travail.
- **Rien ne dépasse des boutons** : l'allemand et le russe sont environ 30 % plus longs que l'anglais. Avant d'envoyer une langue, tester les fenêtres avec des textes allongés : une commande de dev (pseudo-langue qui rallonge chaque texte de 40 %, dans `TesseraDev.lua`) montre les débordements sans attendre les traductions ; corriger la mise en page (boutons qui s'élargissent, texte qui passe à la ligne) plutôt que raccourcir à l'excès.
- **Avertissement** : une nouvelle clé (par exemple `ABOUT_TRANSLATION_NOTE`), vide en anglais et en français. Dans nos traductions : « Traduction générée par Claude (IA), pas encore relue. Tu peux la corriger sur CurseForge. » dans la langue concernée, affichée dans l'onglet À propos (et peut-être une fois au premier lancement). Le traducteur qui relit sa langue vide ce texte.
- **Crédit** : la clé `ABOUT_TRANSLATORS` existe déjà (onglet À propos, ligne « Traduction ») ; le traducteur y met son nom. L'expliquer dans le texte d'appel aux traducteurs.

### Une interface qui s'adapte à la longueur des textes (idée de Braincell1980, 25 octobre 2026)

But : ne plus avoir peur qu'un texte dépasse, quelle que soit la langue ou la taille du texte.
- **Aujourd'hui** : les boutons ont une largeur fixe ; un texte trop long passe en petite police, puis il est coupé par « ... » (`FitButtonText` dans `Options/Options.lua`), l'infobulle garde le texte entier. C'est un filet de sécurité, pas une solution.
- **À faire** : chaque bouton mesure son texte et s'élargit jusqu'à la place disponible dans sa colonne ; au-delà, le texte passe sur deux lignes et le bouton grandit en hauteur. Les rangées de boutons côte à côte passent l'une sous l'autre quand elles ne tiennent plus. Même chose pour les cases à cocher, les listes déroulantes et les onglets : la mise en page se calcule à partir des textes, pas l'inverse.
- **Blocs aux textes coupés (25/11, classé)** : audit fait avec la sonde `/tes debug tronque` (test213) : 32 blocs à l'écran, aucun coupé. Le cas du Cadavre venait d'une largeur personnalisée oubliée, pas d'un défaut. Rien à corriger.
- **Pourquoi c'est la même chose que l'accessibilité** : le test « texte deux fois plus grand » de la feuille de route 1.3 pose exactement ce problème. Un seul chantier règle les deux ; à faire avec la 1.3, en commençant par les fenêtres les plus visibles (barre d'onglets, bandeau de placement, visite rapide).
- En attendant, les traductions gardent les libellés de boutons courts (outil `tools/check_translation.py`, avertissement sur les textes courts qui s'allongent).

### Choisir la langue de Tessera (idée de Braincell1980, 25 octobre 2026)

**Fait sur `next` le 24/11 (1.8, Sonnet 5.5), à tester en jeu** : voir `docs/A-REPRENDRE.md`. Le texte ci-dessous est l'analyse de départ.

Une liste « Langue » (onglet Général) : « Comme le jeu » par défaut, puis chaque langue livrée. Un choix de plus pour le joueur (un francophone qui joue avec un client anglais, par exemple), et un moyen de tester toutes les traductions sans changer la langue du client.
- **Faisable** : toutes les langues sont déjà dans le zip (`Locales/*.lua`, remplies par CurseForge à la publication). Aujourd'hui chaque fichier sort tout de suite si `GetLocale()` n'est pas sa langue ; il faudrait qu'il range ses textes dans une table par langue, et que Tessera choisisse.
- **Difficulté principale** : les réglages sauvegardés ne sont lus qu'après le chargement des fichiers (événement `ADDON_LOADED`), alors que certains textes sont lus dès le chargement (noms des styles dans `Core/Themes.lua`, par exemple). Il faut donc remplir `L` au moment du choix et vérifier que plus aucun texte n'est copié avant. Changer de langue demande un rechargement de l'interface (la liste le dit et propose le bouton).
- **Limites à afficher** : les mots que Tessera prend au jeu (noms de classes, de zones, d'objets, textes de Blizzard) restent dans la langue du client. Chinois et coréen : les polices d'un client occidental n'ont pas ces caractères ; ne les proposer que si le client les affiche, sinon des carrés apparaissent.
- **Quand** : après la 1.0.0 (1.0.1 ou 1.1), car il touche au chargement de tous les textes ; à vérifier avec le mock dans chaque langue. Accessibilité et manette : une liste déroulante ordinaire, déjà utilisable au clavier.
- **Langues non officielles (idée de Braincell1980, 25/10)** : des communautés traduisent WoW Forever par addon, au-dessus du client anglais (relevé du 25/10 sur CurseForge) : ukrainien (UALL Forever de Pekelnyj, très complet, mis à jour le 13/10 ; UA_Forever), polonais (Polish Forever, ForeverPL, Forever Translated), tchèque (Azeroth česky, Czech Quests), hongrois (ForeverHUN).
  - Le client reste en anglais (`GetLocale()` = enUS) : seul le sélecteur permet de choisir ces langues. Piste : quand un de ces addons est chargé, proposer une fois la langue de Tessera qui va avec.
  - (dépassé : plus d'outil CurseForge ; Forever n'a pas d'italien, fichier itIT retiré le 7/11) L'outil de CurseForge ne connaissait que les langues de WoW (deDE, esES, esMX, frFR, itIT, koKR, ptBR, ruRU, zhCN, zhTW) : ces traductions devraient vivre ailleurs, ce qui demande une exception à la règle « anglais et français seulement dans le dépôt » (décision de Braincell1980), ou un petit addon à part par langue.
  - Polices : les polices occidentales du jeu n'ont pas l'alphabet cyrillique, et peut-être pas toutes les lettres tchèques, polonaises ou hongroises (ř, ł, ő) : à vérifier en jeu ; ces addons apportent sans doute leurs propres polices, que Tessera pourrait proposer via LibSharedMedia s'ils les y enregistrent.
  - Contacter leurs équipes (Discord, Reddit) le moment venu : ce sont les mieux placées pour traduire Tessera dans leur langue. Décision du 25/10 : attendre de voir si Tessera « prend » avant de leur poser la question.

## Code

### Tessera en modules optionnels (24 octobre 2026, à l'étude)

Idée de Braincell1980 : une base et des modules de blocs par catégorie (Forever, Personnage, Monde, Progression, Social, Système) dans le même zip, que le joueur active dans la liste des addons. Étude complète, avec mesures, rétrocompatibilité (blocs « fantômes » qui gardent leur place et leur configuration), packaging, risques et inconnues : `docs/etudes/PLAN-modules.md`. Proposé pour la 1.1, après le nettoyage du code et avant les nouveaux blocs. Trouvé pendant l'étude : le vrai poids mémoire vient des profils (environ 200 Ko chacun, tous les réglages enregistrés), pas du code des blocs.


## Guild Self Forever (GSF, addon de guilde de G3nkidan) : un flux DataBroker
- Idée du 4/11 : des blocs pour les membres d'une guilde « autarcie » qui utilise l'addon GSF (statut de l'aventure et des protections, version, demandes ouvertes / mes demandes / mes prises, âge des photos des banques ; pour les officiers : audits en attente, demandes non attribuées). Visibles seulement avec GSF, absents de l'aide et du nombre de blocs annoncé.
- GSF garde tout dans son espace privé (pas d'API publique, pas de DataBroker) et n'a pas de licence : ne pas lire ses fichiers de sauvegarde, ne rien reprendre de son code.
- Voie retenue : si Braincell1980 s'intègre à la guilde, il proposera à l'auteur un flux DataBroker (code + doc) ; Tessera l'affichera alors sans rien ajouter.

## Bloc Temps de jeu : choisir ce qui est affiché (demandé le 5/11) : fait dans la 1.1.0
- Aujourd'hui le bloc affiche le temps passé à ce niveau ; la bulle montre session, niveau et total.
- Option dans l'onglet Texte du bloc : « Affiché : ce niveau / au total / cette session », « ce niveau » par défaut (rien ne change pour ceux qui ont déjà le bloc). Nouveaux textes : traductions de, es, mx, pt à faire importer avant la publication.

## Idées du 6/11 : faites dans la 1.1.0 (sauf le familier : humeur et fidélité seulement ; Pistage retiré ensuite)
- **Bloc Micro-menu** (idée de Braincell1980) : les boutons du micro-menu de Blizzard (personnage, sorts, talents, métiers, quêtes, guilde, Héritage, collections, donjons...) en petites icônes dans un bloc ; évolutif : un menu pas encore débloqué (niveau trop bas) est grisé ou caché, et apparaît quand il se débloque.
- **Options d'affichage par bloc** (liste proposée le 6/11, à trier avec lui) : Temps de jeu (session / niveau / total), Heure et Heure du serveur (12 h / 24 h), Amis et Guilde (« 5 » ou « 5 / 20 », amis Battle.net ou non), Quêtes (« 13 / 40 », « 13 », quêtes terminées), Monnaies (choisir la monnaie), Vitesse (% ou mètres/s), Volume (général, musique, effets), Repos (% ou bulles), Honneur (actuel, actuel / max, %), Héritage (points ou prochaine récompense), Compréhension (rang ou parchemins), Réinitialisation (quotidienne, hebdomadaire, les deux), Chuchotements (nombre ou dernier nom), Mémoire (total ou Tessera seul), Zone (zone, sous-zone ou les deux).
- **Nouveaux blocs proposés** : Pistage (le pistage actif de la minicarte, clic pour changer : herbes, minerais...), Familier du chasseur (humeur, fidélité), Enchantement d'arme temporaire (poisons, pierres à aiguiser, imprégnations du chaman : temps restant), Buffs longs (Bien nourri, élixirs, buffs mondiaux : temps restant), XP par heure et temps avant le niveau suivant, Or gagné pendant la session.
- **1.3, options visibles (6/11)** : Braincell1980 n'a pas trouvé « Échelle de tous les blocs » (page Apparence, section Style). Dans la refonte, les réglages les plus utilisés (échelle globale, style, verrouiller) doivent se voir au premier coup d'œil.

## Idées de blocs du 7/11 (vérifiées avec forever-lint, pas choisies)
- File d'attente (donjon / champ de bataille : temps écoulé et estimé ; `GetLFGQueueStats`, `GetBattlefieldStatus`).
- Calendrier : prochain événement (`C_Calendar`).
- Chrono de combat : durée du combat en cours et du dernier (minuteur de Tessera, aucune donnée secrète).
- Recharges de métier (`C_Spell.GetSpellCooldown`, secret en combat), pour tous les personnages.
- Mal de résurrection (`C_UnitAuras.GetPlayerAuraBySpellID`, peut être secret).
- Écarté : totems du chaman (`GetTotemInfo` secret en combat).
- **Pour la 1.3 (vu dans FlareUI 4.0, MIT)** : son mode manette propose de basculer l'interface en mode manette à la première pression d'une manette (CVar InputDeviceInterfaceStyle), et son menu radial ; à étudier avant la navigation à la manette de Tessera. Règle : suivre les réglages du jeu, ne rien recoder.

## Idées tirées de Broker_Everything (10/11, à étudier une par une, rien codé)
Broker_Everything 5.0.0 est sous GPL v3 et Tessera sous MIT : on reprend seulement les idées, on n'en copie ni code ni textes. Fonctions vérifiées le 10/11 dans le GlobalAPI du client Forever (forever-lint pas encore lancé).
- **Ensembles d'équipement** : le bloc affiche l'ensemble porté ; un clic en équipe un autre, Maj ou Ctrl pour enregistrer ou supprimer (`C_EquipmentSet.UseEquipmentSet`).
- **Titres** : le bloc affiche le titre actuel ; une liste permet de le changer (`SetCurrentTitle`, `GetNumTitles`, `GetTitleName`).
- **Difficulté** : le bloc affiche la difficulté de donjon et de raid ; un clic la change (`SetDungeonDifficultyID`, `SetRaidDifficultyID`).
- **Pistage** : le bloc affiche le pistage actif ; un clic le change (`C_Minimap.SetTracking`).
- **Calendrier** : invitations, événements de guilde et de communauté, fêtes du jeu (déjà dans les idées du 7/11).
- **Canaux de discussion** : liste des canaux actifs et de leurs membres.
- **Journal de guilde** : filtres par action (invitation, départ, promotion, renvoi).
- **Bloc-notes** : par personnage ou pour tout le compte. Demande une fenêtre de saisie.
- **Réglage « nombre seul »** : afficher seulement le nombre, sans texte (« Shorter Broker »).
- **Clic réglable** : actions de clic configurables par bloc (Tessera a déjà Maj + clic ; clic simple, droit et Ctrl à vérifier).

## Habillage de la fenêtre d'options (étude du 25/11, pour la 2.0, rien de codé)
Maquette : https://claude.ai/artifact/6bYLHvVXo2fmWGsxFNnASk (Sonnet 5.5 ; approximation HTML, pas un rendu du jeu). Détail technique : `docs/etudes/SOURCES.md`, FlareUI 7.0.16.
- A « Pierre et bronze » : art du jeu (pierre, cadre de bronze), proche de FlareUI.
- B (préférée de Braincell1980, 25/11, « magnifique ») : fenêtre aux couleurs du style choisi (exemples Tessera, Braise, Sylvestre), sans aucun décor de tesselles (coins et frise refusés : « déjà vus mille fois »). Dessins restants, blancs et teintés : rectangle arrondi, ombre douce, cadre fin, icônes des pages.
- **B partout** (25/11) : la fenêtre d'options prend l'habillage B avec les couleurs de chaque style, y compris The War Within, Midnight et les styles d'interfaces, dont le cadre propre n'est plus utilisé sur cette fenêtre. Les blocs ne changent pas. À préciser avant de coder : le bandeau de placement et les petites fenêtres.
- **Pas d'aperçu du bloc** dans la colonne de droite (Braincell1980, 25/11 : ce serait trop copier FlareUI).
- **Décidé le 25/11 (Braincell1980)** : si cet habillage est codé, ce sera pour la 2.0, sur une branche à elle (en plus de `next`), qui reçoit les mises à jour de `main` à chaque publication. Cela change la règle « pas de branche par version » pour la 2.0. Branche `2.0` créée le 25/11 depuis `next`, versée dans `main` et `next` le 28/11, à supprimer sur GitHub.
- À garder : couleurs par style, contraste élevé (sans décor), texte × 2, forme en plus de la couleur, focus visible pour la manette ; aucun réglage perdu.

### Aperçu en jeu (25/11, Sonnet 5.5, zip test221, pas encore vu en jeu)
- Commande de développement `/tes debug habillage` (Tessera-dev : `SkinPreview.lua`, dessins `DevMedia/` faits par `gen_skin_media.py`). La vraie fenêtre ne change pas, rien n'est enregistré, rien dans ce dépôt ne change le jeu.
- Choix de Braincell1980 : page Blocs avec réglages factices, onglets cliquables, tous les styles, contraste élevé, texte × 2, petite fenêtre et bandeau de placement.
- Couleurs par style (fond, bord, titre) : table `STYLE_COLORS`, une proposition de Claude à juger en jeu, Parchemin en clair. Elle ne reprend pas les cadres de The War Within, Midnight ni des interfaces (« B partout »).
- Dessins : rectangle arrondi (rayons 8 et 14), cadres fin et épais, ombre, losange, coche, croix, flèches, neuf icônes de page. Étirés avec `SetTextureSliceMargins` (listé dans la doc d'API de Forever ; le bouton « Rapport » dit s'il manque).
- Texte × 2 : fenêtre plus large (1360 × 880 au lieu de 1160 × 780), page du milieu défilante, puis réduite pour tenir à l'écran.
- Contrôle fait : faux jeu (la commande ouverte et fermée), rendus hors jeu approximatifs. Pas testés en jeu : découpe des images, dégradés, largeur des textes.
- À trancher après l'essai : couleurs de chaque style, tailles, ce que deviennent les petites fenêtres et le bandeau, découpage du vrai chantier (conseil : Opus 5.5).

### Retour du 25/11 et trois matières (Sonnet 5.5, zip test222, pas encore vu en jeu)
- Braincell1980 sur test221 : « j'aime bien », mais trop lisse, trop futuriste, pas assez fantasy ; la pastille « Or » et les dorés font « jaune pisse ».
- Choix : trois matières à comparer (bouton de la barre de test), décor moyen. Pierre et métal (`UI-Background-Rock`, cadre `UI-DialogBox-Border`) ; Cuir et grimoire (atlas `collections-background-tile`, cadre `UI-DialogBox-Gold-Border`) ; Bois et fer (atlas `Garr_WoodFrame*`, montage de `Blizzard_GarrisonTemplates`). Toutes citées dans le code d'interface de Forever (build 1.60.1.71091).
- Aussi : bordure d'infobulle sur les boîtes et boutons, lumière de la liste des quêtes au survol, cases, flèches, plus/moins, curseur et croix du jeu, icône `INV_Misc_Coin_01`, un seul or plus chaud pour tous les styles dorés (`GOLD`). Contraste élevé : inchangé, sans décor.
- À juger en jeu : teinte et répétition des matières, coins du cadre de bois en miroir, lisibilité. Idée non faite : titres en police Morpheus.

### Matière choisie (25/11, après l'essai en jeu de test222)
- **Décidé par Braincell1980 : « Pierre et métal »** (« incroyable »). « Cuir et grimoire » et « Bois et fer » sont écartés.
- Après d'autres essais (25/11) : « j'ai tout testé c'est excellent, ça passe parfait ».
- Seul défaut signalé (capture) : le « 2.0 » tombe plus bas que « Tessera ». Cause : décalage fixe calculé sur la taille des lettres (`BuildHeader`) ; dans la vraie fenêtre, accrocher la version au titre pour les poser sur la même ligne.
- Ce qui a été validé est la version test222 de `SkinPreview.lua` (Tessera-dev) : la prendre comme référence.
- La vraie fenêtre n'est pas commencée.

### Plan de la vraie fenêtre (25/11, Opus 5.5, rien de codé)
- Choix de Braincell1980 : « Pierre et métal » sur **toutes** les fenêtres de Tessera (options, bandeau de placement, « Tout voir », visite guidée, boîtes de copie, Quoi de neuf ?) ; commandes refaites **comme l'aperçu test222** ; **pas de choix** pour garder l'ancien cadre (aucune donnée enregistrée ne change, pas de T2) ; **deux zips** de test.
- Zip 1 : dessins (`tools/gen_skin_media.py`, `Media/Skin/`), cadre (`Options/OptionsSkin.lua`, appelé par `ns:SkinWindow`), en-tête (version accrochée au titre), colonne de gauche (icônes, survol, focus). Zip 2 : commandes, petites fenêtres et bandeau, aide, changelog 2.0, README, page CurseForge, traductions, checks.
- Conseil : Opus 5.5, effort élevé. Rien sans son « go ».
- Après test223 (25/11, Braincell1980) : la page Blocs **garde sa disposition** (seul le look change, pas de rangement comme la page factice de l'aperçu) ; **titres plus grands** comme l'aperçu (titre de la fenêtre 22, titres de section), les réglages gardent la police du jeu. À faire au zip 2.
- **Listes au survol en style « fenêtre »** (Guilde, Amis, Groupe, menu micro…) : elles gardent l'ancien look en 2.0 (`keepThemeSkin`). Décision de Braincell1980 (26/11) : si on les redessine, partir du **style des blocs**, pas de la fenêtre d'options (**pas de bordure métal**). **Décision du 27/11 (Braincell1980) : ce travail (zip 5) est reporté à une mise à jour future, pas dans la 2.0.**
- Zip 2 (test224, 25/11, Opus 5.5) : commandes du jeu gardées mais redessinées (`ns.Skin.Button`, `Field`, `Dropdown`, `Slider`), cases du jeu inchangées ; `ns:WindowAccents()` suit la palette ; fenêtres en pierre et métal par défaut dans `ns:SkinWindow`, sauf `keepThemeSkin` (listes au survol, menu) ; petites fenêtres (moins de 220 de haut) avec un métal plus fin ; Parchemin sombre (décision du 25/11 : textes du jeu blancs ou dorés).

## Fenêtre d'options 1.3 (maquette du 11/11) [Fait dans la 1.3.0, sauf l'échelle pixel perfect]
Principe : l'essentiel se voit au premier coup d'oeil, le détail est plus bas, le rare est replié. Tous les réglages actuels restent (une refonte n'enlève rien) ; seule leur place change. Commandes sur le modèle des réglages du jeu (◄ valeur ►, curseurs à losange, cases jaunes), pilotables à la manette (D-pad, A, B, LT / RT pour les onglets). Texte × 2 et contraste élevé testés dès le dessin.
- Barre du haut : titre, recherche d'un réglage, ▲ réduire, ✕ fermer.
- Onglets : Blocs, Apparence, Général, Accessibilité (nouveau), Lanceurs, Broker, Profils, puis Aide et À propos.
- Blocs : liste « Sur l'écran » puis « Disponibles ». En tête : interrupteur « Sur l'écran », nom, « Placer ». Essentiel : nom, valeur, icône, style (ce bloc, son groupe ou tous), largeur auto, hauteur, taille d'icône (jusqu'à 200). Position : X, Y, verrouiller. Sections repliables : Apparence de ce bloc, Quand l'afficher, Ce bloc (nom, clics, infobulle). Bas de page : copier sur le groupe ou sur tous, remplacer par, réinitialiser.
- Apparence : style général, échelle (celui du jeu, pixel perfect, personnalisée), groupes, écart, aimantation, préréglages, plan avant ou arrière, export et import.
- Général : déplacement et grille, infobulles, combat, chat, mode streamer, bouton de la minicarte.
- Accessibilité : contraste élevé, taille minimale du texte, couleurs des niveaux, moins d'animations, renvoi vers les réglages du jeu.
- Placement : voir `docs/archive/HISTORIQUE-1.0-1.3.md` (décisions du 11/11).
- Fait au lot 4 (11/11, test96) : onglet Accessibilité, page Blocs en une page avec sections repliables, interrupteur « Sur l'écran », liste « Sur l'écran / Disponibles », style d'un bloc ou d'un groupe (action). Lot 5a (« Placer au pixel », X et Y) : fait dans la 1.3.0 ; échelle (lot 5b) : reportée, voir « Échelle Pixel perfect » plus bas.
- Bandeau d'aide à droite de la fenêtre qui explique le réglage survolé : fait (lot 3b, 11/11) ; recherche, réduire, logo, Maj + molette, liens à copier d'À propos : faits aussi.
La maquette HTML a été dessinée dans la conversation du 11/11 ; elle n'est pas enregistrée dans le dépôt.

### Crédit et leçons de FlareUI (11/11)
Crédit voulu par Braincell1980 : la fenêtre d'options 1.3 est inspirée de FlareUI, de Malkkav (licence MIT, aucun code copié pour l'instant ; si on en reprend, garder la mention « Copyright (c) 2026 Malkkav »). Texte court, à passer par stop-slop : EN « Options window inspired by FlareUI, by Malkkav. » ; FR « Fenêtre d'options inspirée de FlareUI, de Malkkav. » Où : page « À propos » (liens à copier, pas à cliquer : le jeu n'ouvre pas de lien, il faut une boîte de copie, comme `copyFrame` de Options.lua), README, changelog 1.3. Liens lus dans `Settings/Pages/About.lua` de FlareUI 5.1.2 : CurseForge https://www.curseforge.com/wow/addons/flareui et GitHub https://github.com/malkkav/FlareUI.
Bugs de la fenêtre d'options de FlareUI, corrigés chez lui (changelogs 1.1 à 5.1.2 lus), à ne pas reproduire :
- Bouton « Reload now » resté cliquable ou invisible après une fermeture en combat ; Entrée ou Échap en combat qui répondent à une boîte de dialogue en plus du jeu ; rechargement lancé par Entrée.
- Fenêtre ou menu ouvert depuis le mode manette qui bloque le client : FlareUI écoute la manette avec son propre cadre, jamais la navigation de Blizzard (`Settings/PadNav.lua`). Une fenêtre « Nouveautés » qui s'ouvre toute seule en mode manette.
- Boîte de copie de lien qui s'ouvre derrière la fenêtre (2.0.4) : même famille que ton observation du 7/11 sur les niveaux de cadre.
- Curseurs gris au lieu de la couleur du style selon l'onglet ou le survol (1.4.2) ; liste déroulante qui remonte la fenêtre en haut au changement (1.5) ; carte « module éteint » qui cache les résultats de recherche (2.4.0) ; erreur Lua en cherchant (2.5.2).
- Libellés traduits plus longs : boutons qui ne s'adaptent pas, onglets qui dépassent le bord avec l'étiquette NEW (5.1.1, 5.1.2) ; fenêtre trop basse pour une page (2.0.15, 5.0.3).
- Profil importé abîmé qui gèle le jeu ; « tout réinitialiser » qui recoche des cases ; choix de profil qui se propage aux autres personnages (2.0).
- Ouvrir la fenêtre depuis Options > Addons qui ferme celle de Blizzard et peut perdre des changements de touches (2.0).
À reprendre de FlareUI : recherche qui ignore les accents et trouve les anciens noms (utile quand « Afficher » devient « Sur l'écran »), réglages du même sujet regroupés, Maj + molette pour agrandir la fenêtre (70 % à 130 %), fermeture avec « Recharger maintenant / Plus tard » quand un rechargement attend.

## Échelle « Pixel perfect » (reportée de la 1.3, 11/11)
- Choix dans Apparence : échelle du jeu, pixel perfect, personnalisée. Une unité de Tessera = un pixel de l'écran ; Tessera ne touche pas à l'échelle du jeu, seulement à celle de ses blocs. Formule à vérifier en jeu avec `GetPhysicalScreenSize` (`ns:PixelInUI`, Placement.lua, donne déjà la taille d'un pixel). Recalcul au changement de résolution ou d'échelle du jeu. Nouveau champ de profil : T2 (tessera-gate2).
- Décisions déjà prises : sous 50 % permis en pixel perfect, avec une phrase qui le dit ; l'échelle propre d'un groupe s'ajoute par-dessus. Attention : blocs environ deux fois plus petits en 1440p.

## « Montre-moi » élargi (idée de Braincell1980, 11/11, à voir après la 1.3)
Le bouton « Montre-moi » (fenêtre Nouveautés, visite rapide) ouvre l'endroit et fait clignoter le réglage (`ShowHeadWidget`, `ShowRow`, `Blink` dans Options.lua). Pistes : un lien « Montre-moi » dans les lignes de l'aide (une ligne d'aide qui nomme un réglage l'ouvre et le fait clignoter) ; dans les infobulles du panneau d'aide à droite ; dans les messages du jeu qui nomment un réglage (ex. « Ce bloc est caché… » ouvre « Quand l'afficher ») ; depuis le journal des changements (chaque ligne qui parle d'un réglage). Demande une table « ligne d'aide → réglage » à tenir à jour avec les textes.

## Idées vues dans SimplePanel 0.1.23 (12/11, analyse validée par Braincell1980, rien codé)
Addon de Dinoblankie (33 plugins, ~24 000 lignes), **sans licence** : on reprend des idées, jamais son code ni ses textes. Aucun danger trouvé. Étude faite sur les en-têtes et commentaires des modules, pas ligne par ligne.
À étudier une par une (ordre de préférence) :
- **Alts** : tableau de tous les personnages (niveau, XP, repos qui monte hors ligne, lieu, dernière connexion, or). Tessera n'a que l'or par personnage dans le bloc Or.
- **Timers** : alarmes rapides (« dans 10 minutes » ou durée libre), décompte sur le bloc, clignote et sonne, survit au rechargement.
- **Recommandation de l'assistant de premier lancement selon la largeur réelle de la barre**, avec démo en direct pendant chaque étape.
- **Instances et courrier de tous les personnages** : réinitialisations par personnage ; courrier qui va expirer, même hors ligne. À comparer au bloc `instances` et au bloc courrier avant de proposer.
- **Interrupteurs « ne pas me déranger »** (échanges, invitations de canal, filtre de langage) lus depuis les réglages du jeu, sans les recopier.
- **Un œil sur chaque faction** de la fenêtre Réputation du jeu pour choisir la faction affichée (cadres de Blizzard seulement accrochés, jamais modifiés).
- **Lanceurs placés « n'importe où à l'écran »** (en plus de la barre) ; graphiques en fenêtres flottantes avec sélecteur de plage.
- WorldBuffs : seulement si ces buffs existent sur Forever (à vérifier).
Écartés : le message d'addon « SuiteVersions » (envoie la version et la liste des addons au groupe ou à la guilde chaque heure : bruit et vie privée) ; ses fenêtres maison (personnage, métiers, social, guilde : trop lourdes, contraires à « ne pas recoder ce que le jeu offre ») ; le carré de minimap qui retire tout ce que le jeu dessine autour.
Garde-fou : chaque idée ajoutée coûte des textes à traduire en 4 langues et à maintenir ; Tessera a déjà plus de 50 blocs.

- 15/11 : lot Progression (Objectif, XP/h, Composants) et Groupe, Mémoire, Instances codés pour test141. Blocs Forever : à revamper plus tard (Braincell1980). Reste : Munitions, Or de la session, Monde, Système.

- **[Abandonnée le 17/11 : trop de niche] Fréquence de rafraîchissement (idée de Braincell1980, 15/11)** : un réglage global de la fréquence de mise à jour des blocs, peut-être aussi par bloc, et une mention de la mémoire que la première ouverture de la fenêtre d'options peut prendre. Mesures du 15/11 : au repos Tessera ne produit que ~2,8 Ko/s, donc ce réglage serait du confort (petits PC, beaucoup de blocs), pas un correctif de mémoire ; les gros pics venaient de la fenêtre d'options, de la mise en page au déplacement et du nettoyage forcé.

- **Barre sous la minimap de FlareUI (16/11)** : l'idée est d'Ahlen (Discord de FlareUI). Celbrund la code en pull request (trois emplacements gauche, centre, droite, désactivée par défaut, DataBroker et ancrage libre plus tard) ; le FlareUI Helper a dit oui. Braincell1980 ne répond pas pour l'instant. Quand elle existera : regarder ce qu'elle couvre, voir si elle lit DataBroker (les blocs de Tessera s'y brancheraient) et chercher où Tessera ajoute de la valeur. Pas de code à prévoir avant.

- **[Fait, 1.6.0] Liste cliquable Guilde (et Amis), proto de la semaine (16/11)** : un joueur du Discord de FlareUI veut voir les membres en ligne (niveau, zone) et cliquer pour chuchoter, clic droit pour inviter. Panneau maison plutôt que LibQTip (la lib vise Interface 120100, sans version publiée ; non testée sur Forever). Modèle : la liste du micro-menu (`Blocks/MicroMenu.lua`) avec défilement et lignes réutilisées. À vérifier d'abord en jeu : `C_PartyInfo.InviteUnit` sur Forever. Réglage « le clic ouvre : la liste / la fenêtre de Blizzard » pour ne rien retirer. Guilde seule d'abord, Amis (Battle.net) ensuite. Accessibilité et manette dès la conception. Nouveauté : `next`, plutôt 1.6.
  À reprendre seulement si un joueur le demande. Raison : au repos Tessera produit peu de déchets, et dans la mesure du 15/11 les 269 mises à jour de blocs prenaient 5 ms en tout. Masquer un bloc suffit déjà à l'arrêter.

- **[Fait, 1.6.0] 17/11 (idée de Braincell1980) : bloc Chuchotements.** Choix d'afficher ou non le nom du joueur qui chuchote dans le bloc ; l'infobulle liste les derniers chuchotements (10 au plus, avec l'heure) ; à étudier : les rendre cliquables (répondre). Fait en 1.6.0 : historique de 20, épingles, liste cliquable, suppression.

- Listes au survol pour d'autres blocs (Guilde, Amis, Chuchotements et Groupe faits en 1.6) : Quêtes, Réputations, Monnaies, Instances sauvegardées, Talents (changer de build). À décider avec Braincell1980.

- Après la publication de la 1.6 (décidé le 17/11) : ranger le dossier de l'addon. Core/ (moteur, placement, styles, profils), Blocks/ (Modules*.lua), Lists/ (GuildList, FriendsList, GroupList, WhisperList), Options/ (Options*.lua) ; Locales, Media, Licenses inchangés ; à la racine seulement le .toc, Bindings.xml, README, LICENSE, CHANGELOG.md et les notes. Aucun changement visible ; adapter le .toc et tous les outils (mock, luacheck, check_locals, check_docs, zip de test), skill tessera-refactor. **Fait sur `next` le 18/11 (Sonnet 5.5)** : Changelog.lua, Demo.lua et Broker.lua vont dans `Extras/` (choix de Braincell1980) ; même ordre de chargement dans le .toc, code des fichiers identique (empreinte comparée avant / après) ; outils adaptés (check_docs, forever_api_check, api_audit, changelog_md, make_test_zip)  ; livré avec la 1.6.2.
- Clin d'œil de guilde : fait en 1.6 (17/11), caché exprès (ni changelog, ni aide, ni page) ; `GUILD_EMBLEMS` dans ModulesSocial.lua, guildes annexes à ajouter quand Braincell1980 donne leur nom.

## Grille de Blizzard et placement au pixel en Mode édition (demandé le 27/11, pour la 2.0)
Demande de Braincell1980 (27/11, capture du Mode édition de Forever), choix faits :
- **Grille : abandonné le 27/11 (« on touche pas aux grilles de Tessera »)** : la grille de Tessera reste telle quelle ; en Mode édition, Blizzard dessine déjà la sienne. Pour mémoire, l'idée était : copie exacte de celle de Blizzard, dans le mode de placement de Tessera comme en Mode édition : lignes parties du centre de l'écran, ligne du centre en couleur (`EDIT_MODE_GRID_CENTER_LINE_COLOR`, `EDIT_MODE_GRID_LINE_COLOR`), épaisseur au pixel (`PixelUtil.GetNearestPixelSize`), et **même espacement que le curseur de Blizzard** (réglage de compte `Enum.EditModeAccountSetting.GridSpacing`). Code de Forever lu le 27/11 : `Blizzard_EditMode/Shared/EditModeTemplates.lua` (`EditModeGridLineMixin:SetupLine`), `EditModeManager.lua` (`SetGridSpacing`, `IsSnapEnabled`, `EditModeGridMixin`). Aujourd'hui `ns:UpdateGrid` (Core.lua) dessine une grille à part, partie du coin, cachée en Mode édition. Réglage « Grille » de Tessera : à décider (garder pour qui n'utilise pas le Mode édition ?).
- **Au pixel en Mode édition** : clic sur un bloc de Tessera, puis les flèches le déplacent d'un pixel (Maj : 10), comme dans le mode de Tessera.
- **Aimant** : en Mode édition, les blocs de Tessera s'aimantent à la grille de Blizzard quand « Ancrer aux éléments » est coché ; décoché = libre.
- Modèle conseillé : Sonnet 5.5, effort élevé. Nouvelle conversation. Touche le placement (pas les profils, sauf si le réglage Grille change : alors passage T2).

## Fenêtres d'avertissement de Tessera en pierre et métal (demandé le 27/11, pour la 2.0)
Les 21 fenêtres de confirmation de Tessera (`StaticPopup_Show("TESSERA_…")`, par exemple l'avertissement des blocs verrouillés) gardent le cadre gris de Blizzard. Braincell1980 veut qu'elles soient habillées comme les autres fenêtres de Tessera. Les cadres `StaticPopup1…4` sont partagés avec tout le jeu : ne pas les rhabiller ; plutôt une petite fenêtre de confirmation à Tessera (pierre et métal, clavier et manette, Échap) qui remplace les 21 appels. Modèle conseillé : Sonnet 5.5, effort élevé. Nouvelle conversation.
Fait (27/11, Opus 5.5, test248) : `Options/OptionsDialog.lua` ; une à la fois (file d'attente), en haut de l'écran, `defaultButton = 2` sur les 4 fenêtres qui effacent, rien de bloqué derrière ; Échap / B seulement si `hideOnEscape` ; hors combat, clavier et manette (Tab, flèches, croix, Entrée / A) ; en combat, souris et Échap du jeu. 21 fenêtres en tout.

## Réglages d'apparence réunis (demandé le 27/11, pour la 2.0)
Plainte de Braincell1980 (27/11) : « pour changer le style général je dois aller à un endroit, pour changer la police à un autre… trop de réglages qui peuvent être réunis sont éparpillés ». Aujourd'hui : style de tous les blocs dans Style et dispositions (encadré Style), style d'un bloc dans l'onglet **Contenu** (encadré Valeur, « Style à appliquer »), police dans Apparence > Texte, Coins dans Style et dispositions et dans Apparence > Bordure, effets dans Apparence > Effets, taille minimale du texte dans Accessibilité.
Choix du 27/11 : **les deux** :
- **Atelier dans la galerie** : la galerie devient l'endroit du look : styles à gauche ; à droite police, taille, coins, icônes, effets, appliqués en direct aux vignettes ; puis Appliquer (tous les blocs) ou Ce bloc / Son groupe / Tous les blocs.
- **Un encadré réuni dans les options** : dans Style et dispositions, un encadré qui réunit style, police, taille, coins, icônes et effets pour tous les blocs ; la page du bloc a les mêmes réglages, dans le même ordre, **en haut de l'onglet Apparence**, avec le verrou du style (le style du bloc quitte l'onglet Contenu).
Règles : rien n'est retiré (déplacé seulement), la recherche des réglages et « Montre-moi » doivent suivre (`tools/options_renames.txt`, `options_baseline.txt`), les lignes d'aide qui donnent un chemin sont réécrites (nouvelles clés). Passage T2 si un réglage enregistré change de forme. Modèle conseillé : Opus 5.5, effort élevé ; nouvelle conversation ; plan d'abord.
Choix du 27/11 (Braincell1980, plan validé, Opus 5.5) : taille minimale du texte reste dans Accessibilité (l'encadré a la taille du texte des blocs) ; Effets = lueur au survol + valeurs qui glissent (Allure de la barre reste dans son encadré) ; atelier : la colonne de droite montre ce que propose le style cliqué, sauf ce que le joueur a changé lui-même ; blocs verrouillés : les réglages « tous les blocs » de l'encadré ne les touchent pas, sans fenêtre (l'avertissement à 3 boutons reste pour Appliquer un style) ; la Police de l'onglet Accessibilité touche encore tous les blocs, verrouillés compris. En plus (demande du 27/11) : **forme des séparateurs** pour tous les styles : Trait, Losange, Runes, Point (nouveau dessin `hd_sep_dot`), dans Séparateurs (page du bloc) et dans Groupes de blocs (tous les blocs) ; un changement de style remet la forme du style. Pas de T2 (mêmes champs, `separatorStyle` existait).
Fait (zip A, test242, Opus 5.5) : `Options/OptionsLookBox.lua` (`ns.LOOK_ROWS`, `Tools.AddLookRows`), encadré Style des deux pages, style du bloc sorti de l'onglet Contenu, verrou dans l'encadré Style (Réinitialiser ne déverrouille pas, `w.noReset`), forme des séparateurs. test242 validé en jeu (« ça roule ») ; séparateurs redessinés deux fois plus larges (32 × 64, affichés len/2 de large) pour ressembler à leur nom, aussi pour les 4 nouveaux styles (choix de Braincell1980, 27/11), test243 ; puis (27/11) un peu plus petits (18 px au plus, marge aux bouts), calque au-dessus du groupe (certains étaient coupés), et deux formes de plus : Ligne dessinée (trait épais au milieu, fin aux bouts) et Tiret (petit trait en travers), test244 ; puis (27/11) ornements calés sur les pixels de l'écran et au-dessus de tous les blocs du groupe (un était coupé entre Chuchotements et Volume), 3 px d'espace de chaque côté du bloc quand le séparateur est un ornement, Point (petit) et Gros point (l'ancien Point), Airain prend la Ligne dessinée par défaut, test245, validé (« excellent ») ; noms finaux : Ligne, Petit trait (clé `drawn`), Tiret, Losange, Runes, Point, Gros point ; bouton « Plus de réglages... » dans Groupes de blocs.
Fait (zip B, test246, 27/11, Opus 5.5) : l'atelier dans la galerie, `Options/OptionsStyleWorkshop.lua` (`ns.StyleWorkshop`) ; écrit par `ns:ApplyLookToBlocks` (page d'un bloc) et `ns:SetAllBlocksField` (Style et dispositions). Choix de Braincell1980 : fenêtre élargie (1 100) ; même style = seulement ce qui a changé ; manette : A / Entrée prend la ligne ; verrouillés : la colonne suit la réponse « Sauf verrouillés / Eux aussi ». Le glissement des valeurs ne se voit pas sur les vignettes (texte fixe). Pas de T2 (aucun champ nouveau). À juger en jeu.
Fait aussi (test247, 27/11, Opus 5.5, T2) : séparateurs et lueur (forme, couleur) dans les encadrés Style et la colonne ; deux blocs par vignette ; Animer les vignettes ; styles Jade et Améthyste. Idées écartées pour les styles : Braise, Obsidienne (proposées le 27/11, non retenues).
Décision du 27/11 (Braincell1980) : **le style de la fenêtre (Pierre et métal) est bon comme il est, on n'y touche plus.**

## Pour la 2.1 (idées de Braincell1980, 27/11, rien codé)
- **Bloc Camping : `/sit` au clic.** Aujourd'hui le clic lance `/use item:` du kit de camping (`secureMacro`, `Blocks/ModulesForever.lua`). Ajouter `/sit` dans la même macro. À vérifier en jeu avant tout : s'asseoir peut couper l'utilisation du kit (une incantation s'arrête quand on s'assoit) ; sinon, `/sit` d'abord ou un réglage « S'asseoir au clic ».
- **« Le saviez-vous ? » dans la fenêtre d'options.** Agrandir la fenêtre en haut ou en bas pour une bande d'astuces courtes sur Tessera : réglages cachés, ce que fait le clic sur tel bloc, nouveautés… À trancher : place (haut ou bas), une astuce au hasard ou à la suite, bouton « astuce suivante », lien « Montre-moi » vers le réglage, case pour la cacher ; une clé de texte par astuce (traduction facile), lisible avec le texte x2, au clavier et à la manette.

- Ancrage d’un groupe (8 décembre 2026) : [Fait] 2.2.0, 9 points, bloc hors ancrage, collage centré au bord. Un bloc seul est aussi un groupe : il peut s’ancrer.

- [Fait le 15/12 sur `next`, à publier en 2.3.0, Opus 5.5] Cadré le 12/12 : style et disposition enregistrés séparément, communs à tous les personnages, cadre « Mes styles » dans l'onglet Style et groupes (pas dans la galerie, choix de Braincell1980) et « Mes dispositions » dans l'onglet Dispositions ; appliquer avec Annuler ; renommer, mettre à jour, copier en texte, garder un texte reçu. - Pour la 2.3 (8 décembre 2026, demande de Braincell1980) : sauvegarder son propre style, sa disposition, etc. sous un nom choisi, pour les retrouver ou les réappliquer (à cadrer : différence avec les profils actuels, qui gardent déjà tout ; partage par export ?).

## Idées tirées de la Data Bar de FlareUI 7.4.2 (24 décembre 2026, faites dans la 2.4.0)

- [Fait, 2.4.0] Bloc Pierre de foyer : clic droit pour les autres téléportations connues (mage, chaman, druide), boutons sécurisés, hors combat.
- [Fait, 2.4.0] Liste Réputations (déjà prévue) : choisir la faction suivie ; lire les groupes fermés (voir `docs/etudes/SOURCES.md`).
- [Fait, 2.4.0] Bloc Compétences d'armes : montrer toutes les armes tenues (main droite, main gauche, distance).
- [Fait, 2.4.0] Infobulle de l'heure : instances sauvegardées, en option (aujourd'hui dans le bloc Instances).
