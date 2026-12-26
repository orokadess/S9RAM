# S9RAM — Les cinq tapis (Godot 4)

Original Moroccan side-scrolling platformer, inspired by general classic run-and-jump mechanics. The character, art, coins, scenery, story and levels are S9RAM assets; no levels or assets from another game are copied.

## Lancer
1. Décompresser le ZIP.
2. Dans Godot 4, Project Manager > Import, sélectionner S9RAM/project.godot.
3. Import & Edit, puis F5. Pour un niveau seulement, ouvrir sa scène et F6.
4. F11 alterne plein écran et fenêtre.

## Les cinq tapis
Chaque niveau a une couleur dominante différente (rouge, turquoise, or, violet, bleu). La vitesse est de 150 px/s et la vitesse initiale du saut de 432 px/s. Pour atteindre les tapis suspendus au-dessus du sol, se placer à côté, sauter puis se diriger vers le bord pendant la montée. Le dessous est solide.
Les 27 coffres dorés donnent chacun 10 DH une seule fois par tentative de niveau lorsque le joueur les heurte avec la tête en montant. Les 27 passants saluent le joueur sans bloquer ni infliger de dégâts. Les animaux qui patrouillent restent des obstacles.

## Gameplay
- Gauche/droite ou A/D : courir. Espace ou flèche haut : sauter. R : retour au dernier checkpoint (-5 DH et un verre).
- S9RAM traverse Marrakech et économise pour son épouse. Le ciel évolue progressivement de 18h30 à 21h selon la distance parcourue, sans limite de temps. Le temps fictif ne recule pas lors d’une chute.
- Les surfaces sont habillées de tapis géométriques et les murs de pisé. Le terrain est constitué de longues portions de sol, des marches, fossés, plateformes fixes et ponts mobiles, avec des parcours bonus en hauteur.
- Ramasser les pièces de 1, 2 et 5 DH et les petites bourses de 10 DH. Le score ne constitue pas une condition de passage obligatoire.
- Les caisses de marché sont des obstacles solides à franchir. Aïcha Kandicha et les ânes patrouillent; les pics et leur contact coûtent un verre de thé et jusqu'à 5 DH, sans animation de blessure.
- Les drapeaux marocains sont des checkpoints; chacun restaure une fois les 5 verres de thé. Les pièces récupérées ne réapparaissent pas à la chute.
- À zéro vie, Retry relance le niveau et restaure l'argent d'entrée au niveau.
- À la maison, la scène de rencontre reste visible jusqu'au clic sur View score.
- La bande dorée mesure la progression sur la carte, pas le temps.

## Niveaux
Level 1 — 31 sections principales.
Level 2 — 33 sections principales.
Level 3 — 36 sections principales.
Level 4 — 39 sections principales.
Level 5 — 43 sections principales.

Au total : 182 sections principales dont 27 ponts mobiles; 21 plateformes bonus; 951 pièces et 11 bourses; 31 patrouilles; 29 caisses. Les routes sont plus longues en distance que dans l'édition précédente, mais le nombre de plateformes étroites a diminué volontairement pour favoriser le rythme course/saut. Aucune durée de partie garantie.

## Architecture
- scenes/MainMenu.tscn — S9RAM cache ses dirhams. Sélection des cinq niveaux, réglages, meilleurs scores et crédits. Après les retrouvailles du niveau 5, ouvrir le score pour voir la scène du thé avec le chat.
- scenes/levels/Level*.tscn : scènes indépendantes.
- Platforms : sol et ponts, avec collisions; BonusPlatforms : plateformes solides à aborder par le côté; Coins et SavingsPouches : pièces et bourses.
- Checkpoint / ExtraCheckpoints : drapeaux et réapparition. Crates : caisses solides. Hazards : pics; AnimalHazards : Aïcha et les ânes.
- scripts/player.gd : course, saut, idle, animation; SPEED, JUMP_SPEED, GRAVITY pour ajuster.
- scripts/level.gd : HUD, parallaxe, checkpoints, score, transitions et fin.
- scripts/moving_platform.gd : position animée. Travel règle l'axe et la distance; Cycle Seconds la vitesse.
- scripts/animal_hazard.gd : patrouille animée.
- scripts/gift_box.gd, coin.gd et savings_pouch.gd : collecte.
- scripts/game.gd : autoload du score et entrées clavier.
- scripts/dusk.gd règle le fondu de la nuit. assets/skies, assets/atlas : couches indépendantes du coucher du soleil, des montagnes et des nuages.
- assets/player, assets/coins : sprites existants; assets/decor : décoration, maison, bourse, caisse; assets/animals : sprites originaux des animaux.

Pour modifier une plateforme, déplacer son parent entier pour garder collision et art alignés. Pour une pièce déplacer le nœud dans Coins. Tester F6.

## Validation
Tests automatisés réalisés avec Godot 4.8 en mode headless. Les rapports individuels se trouvent dans tests/*_results.txt. Les tests de saut vérifient les transitions entre sections avec les vraies collisions, et désactivent les dégâts pendant les téléportations de vérification; les obstacles sont testés séparément. Les tests de bonus vérifient les deux côtés de chaque plateforme optionnelle, les coffres et les passants; les tests Trail vérifient la course, les caisses et les bourses. Les pièces ne sont pas toutes testées individuellement.

Pas de chronométrage d'une partie jouée à la main, ni de vérification manuelle du rendu graphique plein écran; la durée et l'équilibrage peuvent nécessiter un ajustement après playtest. Pas de sauvegarde persistante ni de commandes tactiles.

Pour relancer les tests, depuis le dossier du projet :
godot --headless --fixed-fps 60 --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --script res://tests/jumps.gd
godot --headless --fixed-fps 60 --script res://tests/bonus.gd
godot --headless --fixed-fps 60 --script res://tests/life_parallax.gd
godot --headless --fixed-fps 60 --script res://tests/polish.gd
godot --headless --fixed-fps 60 --script res://tests/tea_edition.gd
godot --headless --fixed-fps 60 --script res://tests/homecoming.gd
godot --headless --fixed-fps 60 --script res://tests/atlas_edition.gd
godot --headless --fixed-fps 60 --script res://tests/sunset_edition.gd
godot --headless --fixed-fps 60 --script res://tests/trail_edition.gd

## Musique et pluie

M coupe ou réactive le son. La musique instrumentale originale inspirée de la musique amazighe marocaine et des jeux 16 bits continue entre les scènes. Les huit boucles Ogg sont dans assets/audio. Pour régler leurs volumes, ouvrir scripts/journey_audio.gd et modifier les valeurs en dB dans _process.

Le ciel pilote la pluie dans scripts/level.gd. Elle commence au cours du niveau 4 et devient plus dense au niveau 5. Le dessin dans scripts/rain.gd passe derrière les commandes et le compteur. Aucun effet sur les sauts ou les collisions.

Test automatique après import du projet dans Godot 4.8

	godot --headless --fixed-fps 60 --script res://tests/weather.gd

## Sous les tentes

Le thème calme (level5.ogg) accompagne le dernier niveau sous la pluie. Les tentes de scripts/tents.gd couvrent une partie des grandes plateformes fixes. Le son de la pluie diminue de 5 dB sous la toile et les gouttes restent dehors. Les poteaux sont décoratifs.

Les ascenseurs parcourent entre 152 et 208 pixels de bas en haut. Attendre la descente pour monter à bord, puis sauter vers la prochaine plateforme pendant la remontée. Les tests de saut attendent ces fenêtres de passage. Le personnage d'Aïcha est un sprite transparent indépendant dans assets/animals/Aicha_walk.png, animé par le script de patrouille.

## Atlas Dream

Le menu conserve son thème doux dans menu.ogg. Chaque niveau a sa propre musique avec un fondu de 2,5 secondes. Les pistes sont dans assets/audio. La touche M fonctionne aussi pendant le changement de scène.

Le portrait du couple est dans assets/decor/atlas_tea.png. Les voisins utilisent locals.png et le shader pixel_cutout.gdshader. Le texte de la bulle est modifiable dans scripts/neighbour.gd. Le message « Mr7ba alf mr7ba! » apparaît pendant les retrouvailles et sur l'écran du score. Aïcha mesure 76 px et sa zone de collision est restée petite pour préserver la possibilité de sauter par-dessus.

## Oliviers et rencontres

Les oliviers poussent sur les terrasses fixes, en arrière-plan. Les tentes opaques des niveaux 4 et 5 ont un fond en tissu et restent visibles quelle que soit la pluie. Le niveau 3 conserve sa musique. Les niveaux 1, 2, 4 et 5 ont chacun une nouvelle mélodie inspirée des sonorités du niveau 3.

Aïcha utilise quatre poses dans une grille 2 × 2. Le réglage de la hauteur des pas se trouve dans scripts/animal_hazard.gd. Les passants alternent entre une femme seule, deux hommes qui rient ou se disputent et un ancien qui affiche « Lay yrdi 3lik assi S9ram! ». Les passants restent inoffensifs.

Test supplémentaire après import dans Godot 4.8

	godot --headless --fixed-fps 60 --script res://tests/grove.gd

## Atay et étoiles

Deux verres d’atay sur les plateformes Bonus01 et Bonus03 de chaque niveau rendent chacun une vie, sans dépasser cinq. Arriver par le côté, puis marcher sur le verre en haut de la plateforme. Un verre disparaît également si la jauge est pleine. Le compteur reste alors à cinq.

Chaque niveau terminé donne une étoile. Collecter au moins 60 % des DH disponibles donne une deuxième étoile possible. Finir avec deux chutes ou moins en donne une autre. Les deux objectifs sont indépendants. Les DH du niveau incluent les pièces, les bourses et les coffres avant les pénalités. Les économies totales tiennent compte des pénalités. Les chutes du niveau sont celles de la tentative en cours. Après les retrouvailles, choisir View score pour voir le dernier bilan.

Le décor ajoute des figuiers de Barbarie et des arganiers avec des chèvres. Les tentes plus petites apparaissent sur trois plateformes au maximum par niveau pluvieux. Le volume de la pluie a été réduit de 9 dB.

	godot --headless --fixed-fps 60 --script res://tests/atay.gd

## Matin et zellige

Le trajet commence à 07 h 30. Le vent et les oiseaux laissent progressivement place à la musique seule. La pluie arrive après 20 h, au cours du niveau 4. Les musiques restent inchangées. M coupe aussi les ambiances.

Les petits arbres sont des mandariniers. Le bas des grands arbres passe derrière les tapis. Les quatre rangées de locals.png montrent la marche, le salut, le rire et la discussion. Le verre doré est aussi utilisé pendant l’animation de dégustation.

Les écrans de bilan et de fin de partie utilisent le décor de zellige de scripts/zellige.gd. Le calcul des étoiles reste inchangé.
