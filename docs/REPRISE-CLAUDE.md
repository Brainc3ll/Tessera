# Reprise rapide (pour Claude)

But : reprendre le travail sans relire toute l'histoire. Le plan du dossier `docs/` est dans `docs/README.md`. Avant de toucher l'interface des options : `docs/UI-SYSTEME.md`. À lire dans cet ordre : `CLAUDE.md` (les règles de Braincell1980), ce fichier, puis `docs/A-REPRENDRE.md` (l'état du projet et le calendrier). Les idées pour plus tard sont dans `docs/IDEES-FUTUR.md`.

## Démarrer une session (à faire seul, sans que Braincell1980 le rappelle)
Vérifié le 20/11/2026 (Sonnet 5.5). Une session neuve n'a rien : ni dépôts, ni outils.
1. **Dépôts** : appeler `add_repo` avec `access: "push"` pour `Brainc3ll/Tessera` et `Brainc3ll/Tessera-dev` (privé), sans rien tester avant (`gh api` répond 403 tant que le dépôt n'est pas ajouté). Cloner un dépôt à la fois, timeout 10 min : `git clone --depth 1 -b next https://github.com/Brainc3ll/Tessera /home/claude/tessera`, puis `git clone --depth 1 https://github.com/Brainc3ll/Tessera-dev /home/claude/tessera-dev`, puis `register_repo_root` pour chacun. Pousser avec `git -c push.negotiate=true push`.
2. **Outils** (dans cet ordre ; sans `apt-get update` d'abord, apt répond « Unable to locate package ») :
   `apt-get update && apt-get install -y lua5.1 luarocks` (donne aussi `luac5.1`) ; `luarocks install luacheck` ; `pip install --break-system-packages forever-lint` ;
   `mkdir -p /home/claude/luals && cd /home/claude/luals && curl -sSL https://github.com/LuaLS/lua-language-server/releases/download/3.19.2/lua-language-server-3.19.2-linux-x64.tar.gz | tar xz` (binaire : `/home/claude/luals/bin/lua-language-server`) ;
   `git clone --depth 1 https://github.com/Ketho/vscode-wow-api /home/claude/vscode-wow-api` et `git clone --depth 1 -b forever https://github.com/Ketho/BlizzardInterfaceResources /home/claude/BlizzardInterfaceResources`.
3. **Sources de documentation, ce qui passe et ce qui ne passe pas** (testé le 20/11) :
   - Le terminal ne sort que vers GitHub et les dépôts de paquets. Lisibles en `git clone` ou `git ls-remote` : `BigWigsMods/WoWUI` (branche `forever`), `Gethe/wow-ui-source` (branche `forever`), `Ketho/BlizzardInterfaceResources` (branche `forever`), `Ketho/vscode-wow-api`, `hastecraft/forever-icons`, `Stanzilla/WoWUIBugs`, `JoseArgento/forever-lint`, les dépôts de polices. `gh api` ne marche que sur les dépôts ajoutés avec `add_repo` ; pour une archive de release d'un autre dépôt, `curl -L` sur l'URL de téléchargement.
   - **Le jeu est Forever, pas Retail** (rappel de Braincell1980, 20/11) : Forever est bâti sur Classic avec quelques fonctions de Retail. Ordre de confiance pour savoir si une fonction existe et ce qu'elle rend : 1) une sonde en jeu, 2) `Ketho/BlizzardInterfaceResources` branche `forever` (`tools/forever_api_check.py`), 3) le code d'interface de Forever : `BigWigsMods/WoWUI` branche `forever` (lien de Braincell1980, 20/11 ; commit nommé d'après le build, `1.60.1.70959` le 17/11 ; code dans `Interface/AddOns/`, `git clone --depth 1 -b forever`, 56 Mo) ou `Gethe/wow-ui-source` branche `forever`, ou un zip FrameXML que Braincell1980 envoie, 4) `https://wowlua.dev/` (lien de Braincell1980, 20/11) : référence d'API consultable pour le client « camelot » (Forever), environ 5 115 fonctions et 1 819 événements d'après sa page d'accueil, avec le niveau d'implémentation de chaque entrée ; auteur non nommé (dépôt GitHub du compte DomenikIrrgang), non affilié à Blizzard : source pour recouper, jamais seule ; WebFetch lit la page d'accueil, les fiches n'ont pas été testées, 5) les pages du wiki et les annotations de `Ketho/vscode-wow-api`, qui décrivent surtout Retail : une indication à vérifier, jamais une preuve. Ne rien écrire dans un bloc d'après Retail seul.
   - **Changements d'API de Forever, patch par patch** : `https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes` (lien de Braincell1980, 20/11) ; couvre le passage du build 12.1.5 (69952) à 1.60.1 (70205, 2/10/2026) ; ajouts (176), changements, retraits, événements. Lu le 20/11 : seulement les 100 000 premiers caractères sur 332 145 (WebFetch : `offset` pour la suite). À relire quand un nouveau patch de Forever sort : chercher sa page « API changes » sur le wiki.
   - Le web passe par WebSearch et WebFetch. `warcraft.wiki.gg` (pages API) : marche. `wago.tools` et `townlong-yak.com` (le bon lien pour le code de Forever : `https://www.townlong-yak.com/framexml/forever`, donné par Braincell1980 le 20/11) : WebFetch les refuse (robots), et on ne les contourne pas avec curl. Pour du code de Forever, lire plutôt `Gethe/wow-ui-source` (branche `forever`) ; pour une donnée de wago.tools ou de townlong-yak, demander à Braincell1980 de coller le résultat.

4. **Nouveautés de Forever, à vérifier régulièrement** (demande de Braincell1980, 20/11) : au début de chaque session Tessera, `git ls-remote https://github.com/BigWigsMods/WoWUI.git forever`. Dernier état vu : commit `6e61df7`, build `1.60.1.71542` (vu le 22/12, Sonnet 5.6 : Mode Édition, taille de raid 20 à la place de 25 ; `C_Navigation.GetDistance` ne rend rien quand la position du joueur est restreinte ; listes de langues des réglages et ouverture de l'abonnement en boutique ; Tessera n'utilise rien de tout cela. Avant : commit `f632d6c`, build `1.60.1.71139` (25/11, vu le 26/11 : seuls `Blizzard_WorldMap.lua` et `Blizzard_CatalogShop_ProductCards.lua` changent, Tessera n'utilise ni l'un ni l'autre ; avant : `6a81568`, build `1.60.1.71091`, 24/11 ; vu le 25/11 : 16 fichiers d'interface changés depuis 70959, dont la liste d'amis et les menus de joueur ; recherche dans Tessera : seul `ToggleFriendsFrame` est concerné de loin, rien testé en jeu). Si le commit a changé, le build a changé : cloner (`--depth 1 -b forever`), comparer avec l'ancien clone (`git diff --stat` si les deux historiques sont là, sinon les listes de fichiers), repérer ce qui touche les blocs de Tessera (API, événements, textes) et le dire en deux lignes à Braincell1980. Puis mettre à jour le commit et le build dans cette ligne.)

## En une phrase
Version en jeu : 2.3.1, publiée le 22/12 (correctif des listes au survol). Avant : 2.3.0, publiée le 15/12 (Mes styles et Mes dispositions, 20 correctifs d'export). Avant : 2.2.0, publiée le 08/12 (point fixe d'un groupe, grille centrée, aide rangée par tâche).

## Journal court
- 24/12 : 2.4.0 codée sur `next` (Opus 5.6), test299 envoyé : listes Réputations et Téléportations, toutes les armes tenues, instances dans l'infobulle des horloges.
- 22/12 : **2.3.1 publiée** (Sonnet 5.6 ; code Sonnet 5.5), test298 validé : les listes au survol ne se ferment plus au passage sur un bloc voisin.
- 17/12 : squelette commun des listes Amis, Groupe, Guilde (`Lists/PlayerList.lua`, Opus 5.5, sur `next`), relevé `tools/lists_snapshot.lua` identique avant / après, test297 validé ; défaut ancien trouvé (liste fermée en traversant un bloc voisin) : correctif sur `main` décidé, nouvelle conversation, puis Quêtes et Réputations.
- 17/12 : audit d'optimisation rendu (Opus 5.5, `docs/etudes/AUDIT-optimisation.md`, rien changé, gain joueur quasi nul) ; prochain sujet décidé : listes Quêtes et Réputations, squelette commun des listes d'abord (nouvelle conversation).
- 15/12 : titre CurseForge/Wago « Tessera: customizable data blocks and bars » (Sonnet 5.5) ; prochain sujet décidé : audit d'optimisation du code (rapport d'abord, nouvelle conversation, Opus 5.5 effort élevé), voir A-REPRENDRE.
- 15/12 : **2.3.0 publiée** (Opus 5.5 pour le code, Sonnet 5.5 pour les traductions et la publication), test296 validé : Mes styles / Mes dispositions, 20 correctifs d'export trouvés par `tools/stress_looks.lua` ; traductions de/es/mx/pt faites, prepush full vert.
- 08/12 : **2.2.0 publiée** (Opus 5.5) : point fixe d'un groupe, grille centrée, aide rangée par tâche en 16 sujets, réglages sans sens masqués sur Tous les blocs / groupes / lanceurs, correctif Guilde en combat (ex-2.1.2), page CurseForge raccourcie et titre « Tessera: customizable info blocks and bars » ; dossier `docs/` rangé.
- 06/12 : **2.1.1 publiée** (Opus 5.5) : infobulle Or refaite de zéro (pièces placées par Tessera, le jeu mesure les textures en ligne ~3 px trop court), onglets « Style et texte » / « Cadre et icône ».
- 05/12 : **2.1.0 publiée** (Sonnet 5.5) : fenêtre d'options triée en groupes, encadrés repliables, look bronze par défaut, icônes simples de Tessera.
- 28/11 : **2.0.0 publiée** (Opus 5.5) : six styles arrondis, galerie de styles, fenêtres pierre et métal ; 1.9.0 fondue dedans.
- Plus ancien : `docs/archive/JOURNAL.md`.

## Avant chaque publication
- Traductions : depuis la 1.1.0 (décision du 6/11), toutes les langues sont dans `Locales/` ; plus d'outil CurseForge. Avant de publier, Claude traduit les textes nouveaux ou changés (de, es, mx, pt) directement dans ces fichiers et les vérifie (`tools/check_translation.py`). Les traducteurs envoient une PR ou une issue « Translation » (`docs/TRANSLATING.md`).

## Limite de Lua : 200 locales par fichier (décidé le 13/11)
Un fichier ou une fonction de plus de 200 variables locales actives ne se charge pas ; le faux jeu ne la montre qu'une fois la limite dépassée. `tools/check_locals.py` échoue à 160 locales ou 50 upvalues. Un fichier proche de la limite se découpe avant d'y ajouter quoi que ce soit, sans changement visible pour les joueurs. Les blocs de données vont dans le fichier `Modules*.lua` de leur catégorie ; l'ordre des anciens blocs est `ns.MODULE_ORDER` (liste des blocs, options, place par défaut).

## Travailler avec Braincell1980
- Toute commande de sonde ou de test (`TesseraDev.lua`) affiche son résultat dans une fenêtre à copier (`ns:ShowTextWindow`, Ctrl+C), pas seulement dans le chat ; chaque commande donnée à Braincell1980 va dans son propre bloc de code, prête à copier (règle du 20/11).
- Dossier du jeu pour WoW Forever : `World of Warcraft/_forever_/Interface/AddOns/` (pas `_classic_`).
- Il ne code pas : il donne les idées et teste en jeu (Linux, Fedora). Lui répondre en français, court et clair ; code, commentaires et commits en anglais.
- Il signale les bugs avec des captures ; chaque correction part dans un zip de test numéroté (prochain numéro : voir A-REPRENDRE, « Où on en est »), qu'il teste avant tout commit de publication.
- Proposer avant de coder une nouveauté ; corriger directement un bug.
- Systématique (10/11), avant de lancer le code : demander si c'est une correction de bug (`main`) ou une nouveauté (`next`), dire s'il doit changer de modèle, détailler ce qu'il faut installer, poser les questions, puis attendre son « go ».
- Ne jamais publier sans « on publie » (ou un « go » clair en réponse à la question).
- Signaler ses biais quand ils apparaissent ; ne rien inventer (lire le code ou la source, sinon le dire).
- Textes anglais pour les joueurs : skill `stop-slop` ; français : mêmes principes.

## Skills (compte de Braincell1980)
`tessera-checks`, `tessera-test-zip`, `tessera-release`, `tessera-bug-fix`, `tessera-ui-addon-study`, `tessera-wrap-up`, `tessera-report-triage` (retours des joueurs), `tessera-refactor` (nettoyage de la 1.1), `tessera-gate2` (changements risqués T2 : sauvegarde, profils, export) : les utiliser plutôt que de relire les commandes ci-dessous. Les skills génériques « Lua » publiques (ex. Mindrally) ne conviennent pas à WoW (snake_case, `require`) : ne pas les installer.

## Outils et commandes
- Textes du jeu : modifier `tools/gen/*.py` (une clé par ligne ; une ligne ajoutée = une nouvelle clé), puis :
  `python3 tools/gen/build.py` (les textes de la bêta des rangées, `ROWS_`, `MENU_ROW_ALIGN`, `ROW_ALIGN_`, sont exclus par défaut depuis le 21/11)
  puis `lua5.1 tools/export_locales.lua . enUS docs/localization/enUS.lua` (et `frFR`).
- Vérifications (toutes, à chaque changement) :
  `luacheck .` ; `lua5.1 tools/mock_run.lua . enUS` (et `frFR`, `"frFR broker"`) en cherchant **`ERROR` dans toute la sortie** (pas seulement la dernière ligne) ; `lua5.1 tools/fuzz_blocks.lua .` ; `lua5.1 tools/check_docs.lua .` (`release` avant une publication) ; `python3 tools/api_audit.py <lua-language-server> <vscode-wow-api>` ; `python3 tools/forever_api_check.py <BlizzardInterfaceResources, branche forever>`.
- Aucun réglage perdu (11/11) : `tools/options_baseline.txt` liste les réglages de la fenêtre d'options (161 en anglais, relevés par le faux jeu : `MOCK_WRITE_OPTIONS=1 lua5.1 tools/mock_run.lua . enUS`). Le faux jeu (enUS) échoue (`STEP ERROR: option lost`) si l'un manque ; un réglage renommé se déclare dans `tools/options_renames.txt` (`ancien<TAB>nouveau`), jamais supprimé. Limite : il ne voit que les réglages que le faux jeu ouvre (pages, blocs, quelques sélections), et pas leur page.
- Simulateur avec les vraies positions des cadres : `MOCK_GEOMETRY = true` après avoir chargé `tools/mock_run.lua` (voir le test des dispositions toutes prêtes dans `mock_run.lua`).
- Changelog : `Extras/Changelog.lua` puis `lua5.1 tools/changelog_md.lua > CHANGELOG.md`.
- Zip de test : `TesseraDev.lua` (commandes de test, galerie `/tes debug hd`) et `make_test_zip.sh` sont dans le dépôt **privé** `Brainc3ll/Tessera-dev` (jamais dans ce dépôt public ni dans une publication). Le cloner dans `/home/claude/tessera-dev`, puis `sh /home/claude/tessera-dev/make_test_zip.sh testNN <dossier>`.
- Publier (après « on publie ») : version dans le .toc, entrée datée en haut de `Extras/Changelog.lua`, `check_docs.lua . release`, pousser `main`, puis
  `gh api -X POST repos/Brainc3ll/Tessera/actions/workflows/release.yml/dispatches -f ref=main`
  et suivre le run par l'API REST. Le workflow envoie l'anglais et le français à CurseForge. La description (`docs/pages/description.md`, la même pour CurseForge et Wago), le titre et le résumé (`docs/pages/summary.md`) se recollent à la main.

## Limites de cet environnement
- GitHub : pas de suppression de branche, pas de réglages du dépôt (description « About »...), pas de GraphQL : Braincell1980 le fait.
- Ne jamais toucher aux secrets `CF_API_KEY` et `WAGO_API_TOKEN`.
- Le réseau du terminal ne sort que vers GitHub et les dépôts de paquets ; le web passe par WebSearch / WebFetch. Détail et installation : section « Démarrer une session » en haut de ce fichier.

## Décisions déjà prises (ne pas les reproposer)
- 12/11 : style **Aurore** pour DaylightUI (API publique : `Skin`, `Font`, `Accent`, jamais son code ; imitation sans l'addon). DaylightUI n'est **pas** dans la liste des addons d'affichage du mode DataBroker : il l'activerait seul et cacherait tous les blocs. Une note explique le partage et le mode.
- 12/11 : Tessera attend la fermeture du tuto des autres interfaces (installateur, visite) avant bienvenue, nouveautés, avis DataBroker et proposition de style (`ns:WhenOtherUIFree`, noms lus dans leur code, `docs/etudes/SOURCES.md`). Pas de style GW2 UI pour l'instant (licence inconnue).
- Dès la 1.3, chaque chantier prépare l'accessibilité et la manette (règle dans CLAUDE.md, détail dans A-REPRENDRE) : rien ne doit être refait pour elles.
- Placement libre au pixel (rc8) : plus de recentrage automatique ; un bloc masqué garde sa place ; les rangées des barres toutes prêtes partent du bord gauche de la barre et restent bord à bord ; un groupe s'aligne par ses bords extérieurs. Le resserrement des voisins d'un bloc masqué : option « à l'étude » (il causait la plupart des bugs).
- Rien ne disparaît pour un joueur qui avait une option ; ses dispositions continuent de marcher.
- FlareUI est traité comme ElvUI, EllesmereUI, GW2 UI : dans les textes du jeu, seulement le nom de son style. Les cadres des interfaces connues (chevauchements, aimantation) sont dans `ns.KNOWN_UI_FRAMES` (Core.lua), avec des noms lus dans leur code.
- Le mode démo reste (il ne faut pas le retirer : il existe depuis la rc5).
- La version Retail n'est pas une priorité. La bêta des rangées est rangée (branche `archive/refonte-rangees` du dépôt privé Tessera-dev depuis le 25/10). L'accessibilité puis la manette se font sur `next`.
- Fonctions, CVars et événements du vrai client Forever : `Ketho/BlizzardInterfaceResources`, branche `forever` (test `tools/forever_api_check.py`).
- Code de l'interface de Blizzard pour Forever : `Gethe/wow-ui-source`, branche `forever` (Forever = « Camelot » dans ce code) ; ce qu'on y a trouvé : `docs/etudes/SOURCES.md`, 25/10.
- Titre CurseForge et Wago « Tessera: customizable data blocks and bars » (15/12, choix de Braincell1980 ; avant : « Tessera: customizable info blocks and bars » (8/12) ; avant : « Tessera: little info blocks you put anywhere », 6/11, écrit par Braincell1980 pour éviter les formules « IA » ; avant : « Tessera – Info Blocks That Snap Together for WoW Forever » (24/10, par Braincell1980 : « Forever » dans le titre pour la recherche) ; le mot « data » avait été évité jusqu'au 8/12 (les joueurs le prenaient pour un enregistreur de statistiques) ; Braincell1980 l'a repris dans le titre le 15/12.
- Styles FlareUI et FlareUI carré : fond à 50 %, comme FlareUI 2.4.1.
- Groupe de style (7/11) = la barre fusionnée + les rangées accrochées dessous (`ns:GetStyleGroup`), nommé d'après son premier bloc ; les espaces gardent leur allure comme avec « Tous les blocs ».
- Logo (25/10) : logo texte « Tessera. » en Outfit gras (police libre, licence OFL) avec une tesselle turquoise ; Friz Quadrata, la police du jeu, n'est pas libre ; icône : un T et une tesselle dorée sur turquoise. Fichiers dans `docs/art`. Les images générées (Gemini) et les dessins « peints » ont été écartés (trop « IA »).

## Pièges déjà rencontrés
- **Noms de périphériques audio en Latin-1 (25/11)** : sous Wine ou Proton, le jeu peut nommer une sortie audio avec des octets non UTF-8 (« St\233r\233o »). Mis tels quels dans une boîte de texte ou le chat, ils vident les fenêtres à copier, même celle de FlareUI, jusqu'au `/reload`. `ns.VolumePresets.Utf8Fix` les convertit ; toute sonde qui affiche des noms donnés par le jeu double les `|` et écrit les octets hors ASCII en hexadécimal.
- **Ne pas proposer une fonction de Retail sans la sonder (25/11)** : j'ai proposé un bloc Difficulté de donjon et de raid, repris d'un addon Retail et de nos notes du 10/11 ; Forever n'a pas cette difficulté (Braincell1980). Les « fonctions vues le 10/11 » ne sont pas une preuve : sonder en jeu avant de promettre un bloc, et dire d'où vient chaque idée (Retail ou Forever).
- Export : ne jamais casser la lecture des anciens textes (`TESSERA1:`, `TESSERA2:`) ; `tools/fixtures/` contient de vrais textes de la rc9 que le simulateur doit toujours importer.
- Ne jamais ajouter une ligne à une entrée du changelog déjà publiée : ouvrir l'entrée suivante.
- Les tests : lire toute la sortie (une erreur de `mock_run` s'affichait avant la dernière ligne).
- Bordures fusionnées : le cache `seamKey` compte la taille ; `ReanchorAll` le vide.
- Bloc masqué : sa largeur est `cfg.slotW` (la dernière fois qu'il était affiché), jamais son texte, qui peut être un vieil exemple.
- Une barre et ses rangées comptent comme un seul ensemble (`GetVisualRoot`) pour devant / derrière.
- Le cadre d'aide de la visite rapide partage un seul bouton d'action entre les étapes : le réactiver à chaque étape.
- Sous Linux (Wine), après une capture d'écran, les menus déroulants du jeu ne répondent plus jusqu'à un Alt-Tab : c'est le focus de Wine, pas Tessera. Un Alt-Tab peut aussi relancer une mise en page.
