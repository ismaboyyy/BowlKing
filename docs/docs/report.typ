#import "template.typ": *

#show: project.with(
  title: "BowlKing",
  course-name: "MA_AddMoApp",
  authors: (
    "Ismail Mehmeti",
    "Justin Gachet",
    "Jean-Nicolas Thurre"
  ),
  class: "MSE",
  years: "2026",
  version: "Version 0.1"
)

#let todo(body) = block(
  fill: rgb("#FFF4CC"),
  inset: 8pt,
  radius: 4pt,
  width: 100%,
)[*TODO :* #body]

#let screen(path, caption) = figure(
  image("../design/screens/" + path, height: 9cm),
  caption: caption,
)

= Résumé

BowlKing est un jeu de bowling mobile en Flutter, pour Android et iOS, inspiré du bowling de _Wii Sports_ et avec un style visuel proche de _Candy Crush_. Le joueur tient son téléphone comme une boule : il vise en tournant le téléphone, puis fait le geste du lancer. Le gyroscope et l'accéléromètre captent la direction et la force du geste, une vibration confirme que le lancer est reconnu, et une animation dessinée en Canvas montre les quilles qui tombent. Le jeu suit les règles du bowling (strikes, spares, dixième frame), avec 1, 3, 7 ou 10 quilles et 1 à 10 frames, et garde le meilleur score sur le téléphone. L'application est disponible en anglais et en français.

Le code suit une architecture en couches (présentation, domaine, données) avec des Cubits pour l'état et des repositories comme seule porte vers les capteurs, le stockage et l'audio. La logique de jeu est du Dart pur, couverte par des tests unitaires, de Cubit et de widgets. L'utilisabilité est évaluée par un test utilisateur avec les questionnaires SUS et UEQ.

#todo[Compléter le résumé avec les résultats SUS et UEQ et l'état final du prototype.]

= Introduction

== Contexte

Ce projet est réalisé dans le module _Advanced Mobile Applications_ (MA_AdMoApp) du MSE, par un groupe de trois. Les lignes directrices demandent une application Flutter avec une interface graphique, qui tient compte du contexte de l'utilisateur et qui utilise au moins un capteur pour faciliter ou améliorer l'interaction, en au moins deux langues.

BowlKing répond à ces contraintes par son cœur même : le capteur n'est pas un ajout, c'est la manette. Le geste physique remplace le bouton.

== Objectifs

Les objectifs du cahier des charges (annexe A) :

- livrer un jeu de bowling solo jouable, contrôlé par un vrai geste de lancer ;
- utiliser le gyroscope comme capteur principal, avec un retour par vibration à chaque lancer ;
- offrir des écrans pour configurer la partie, préparer chaque lancer et voir les quilles restantes ;
- objectif optionnel : un mode multijoueur en ligne.

Le mode multijoueur n'a pas été réalisé. L'équipe a choisi de soigner le cœur du jeu (détection du geste, visée, animation, retours sonores et haptiques) plutôt que d'ajouter une partie réseau.

== Technologies utilisées

*Flutter et Dart.* Flutter est le framework multiplateforme de Google. Un seul code Dart produit l'application Android et iOS. Flutter dessine lui-même chaque pixel avec son moteur de rendu, ce qui permet un style visuel identique sur les deux plateformes et des dessins sur mesure avec `CustomPainter`. Le _hot reload_ a beaucoup accéléré le réglage des écrans et des animations.

*Capteurs.* Le paquet `sensors_plus` donne accès aux flux du gyroscope (vitesse de rotation en rad/s sur trois axes) et de l'accéléromètre (dont la gravité, qui donne la verticale).

*Autres paquets.* Le tableau suivant liste les dépendances. Ce sont les seules autorisées dans le projet : toute nouvelle dépendance doit être validée par l'équipe.

#table(
  columns: (auto, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Domaine*], [*Choix*]),
  [État], [`flutter_bloc` et `equatable` (Cubits, états immuables)],
  [Capteurs de mouvement], [`sensors_plus` (gyroscope et accéléromètre)],
  [Vibrations], [`vibration`],
  [Audio], [`audioplayers` (effets sonores et musique)],
  [Stockage], [`shared_preferences` (record, langue, barrières)],
  [Langues], [`flutter_localizations` et `intl`, fichiers ARB (anglais, français)],
  [Écran de lancement], [`flutter_native_splash`],
  [Icône], [`flutter_launcher_icons` (outil de développement)],
  [Dessin], [`CustomPainter` et `AnimationController` (Flutter)],
  [Qualité], [`flutter_lints`, `flutter_test`, `bloc_test`, `cspell`],
)

= Le jeu

== Déroulement

Une partie suit toujours le même parcours : Splash, Accueil, Partie, Fin de partie, puis retour à l'accueil ou nouvelle partie.

+ *Splash.* Le logo apparaît avec un jingle. Pendant ce temps, l'application vérifie la présence du gyroscope et de l'accéléromètre et choisit la langue.
+ *Accueil.* Le joueur voit son record et règle la partie : nombre de quilles (1, 3, 7 ou 10), nombre de frames (1 à 10), barrières dans les gouttières, langue.
+ *Préparation du lancer.* Le joueur voit le tableau des scores, les quilles debout et choisit le poids de la boule (légère, moyenne, lourde).
+ *Visée et lancer.* Le joueur tient le téléphone immobile pour la calibration, tourne le téléphone pour orienter une flèche sur la piste, confirme la visée, puis balance le bras en arrière et en avant.
+ *Résultat.* Une vibration confirme le lancer. La boule roule, les quilles tombent, et un grand texte annonce STRIKE !, SPARE !, GOUTTIÈRE ! ou MISS !.
+ *Lancer non détecté.* Deux vibrations signalent que le geste n'a pas été reconnu. L'écran donne des conseils et le joueur réessaie avec la même visée.
+ *Fin de partie.* Le score final s'affiche, avec « Nouveau record ! » s'il bat l'ancien.

#grid(
  columns: 3,
  gutter: 8pt,
  screen("splash-screen.png", [Splash]),
  screen("home-screen.png", [Accueil]),
  screen("throw-setup-screen.png", [Préparation du lancer]),
)

#grid(
  columns: 3,
  gutter: 8pt,
  screen("calibration-screen.png", [Calibration]),
  screen("aim-confirmed-screen.png", [Visée confirmée]),
  screen("swing-screen.png", [Lancer]),
)

#grid(
  columns: 3,
  gutter: 8pt,
  screen("result-screen.png", [Résultat]),
  screen("throw-not-detected-screen.png", [Lancer non détecté]),
  screen("game-over-screen.png", [Fin de partie]),
)

#figure(
  image("../design/screens/no-motion-sensor-screen.png", height: 9cm),
  caption: [Aucun capteur de mouvement : la page nomme le capteur manquant.],
)

#todo[Les captures Swing, Visée confirmée et Résultat ne montrent pas encore la barre de puissance ajoutée ensuite. Les remplacer avant le rendu.]

== Règles

Le jeu suit le bowling standard, adapté au nombre de quilles et de frames choisi :

- une frame compte jusqu'à deux boules ; toutes les quilles à la première boule font un strike, à la deuxième un spare ;
- un strike compte ses quilles plus celles des deux boules suivantes, un spare plus celles de la boule suivante ;
- la dernière frame fonctionne comme la dixième du bowling : un strike ou un spare donne des boules bonus, jusqu'à trois ;
- le score maximal est 3 × quilles × frames (300 pour 10 quilles et 10 frames) ;
- un seul record est gardé pour tous les réglages.

Les quilles sont placées comme au bowling. Chaque disposition commence par la quille de tête et grandit vers l'arrière, donc une petite disposition est l'avant de la suivante.

== Le lancer

La règle du lancer est une proposition que l'équipe teste encore sur les téléphones.

- La flèche part du centre de la piste. Sa direction confirmée donne une trajectoire droite : la boule ne fait pas de courbe.
- La puissance est la vitesse du geste vers l'avant, rapportée à la vitesse de pleine puissance de la boule.
- Une boule plus lourde touche les quilles sur un passage plus large, mais demande un geste plus fort pour la pleine puissance.
- Les quilles sur le passage de la boule tombent, et chacune peut faire tomber celles juste derrière elle. Cette chance dépend de la boule et de la puissance.
- Avec les barrières, la boule longe la barrière. Sans elles, une boule qui sort de la piste finit dans la gouttière.

#table(
  columns: 4,
  stroke: 0.5pt + luma(180),
  table.header([*Boule*], [*Passage (espacements de quilles)*], [*Chance de chaîne à pleine puissance*], [*Pleine puissance (rad/s)*]),
  [Légère], [0,5], [0,4], [6],
  [Moyenne], [0,6], [0,55], [9],
  [Lourde], [0,7], [0,7], [12],
)

= Expérience utilisateur

Ce chapitre relie les choix de BowlKing aux concepts du cours _Interaction & Evaluation_.

== Le cycle de l'action de Norman

Le cours décrit l'interaction comme un cycle : but, intention, action, puis perception, interprétation et évaluation du résultat. Un bon design réduit deux écarts.

*Écart d'exécution : le joueur sait-il quoi faire ?* Le geste du lancer n'a pas de bouton visible, c'est le principal risque du jeu. BowlKing le réduit à chaque étape :

- chaque phase affiche une consigne courte (« Garde le téléphone immobile », « Tourne ton téléphone pour orienter la flèche », « Balance ton bras en arrière, puis en avant ») ;
- la flèche est grisée pendant la calibration, puis s'éclaire quand le joueur peut viser ;
- la visée est une étape séparée, confirmée par un bouton, avant le geste. Le joueur ne doit pas viser et lancer en même temps ;
- le geste imite un vrai lancer de bowling, ce qui s'appuie sur ce que le joueur connaît déjà (correspondance avec le monde réel).

*Écart d'évaluation : le joueur comprend-il ce qui s'est passé ?* Le joueur a souvent le bras en mouvement et ne regarde pas l'écran. Le retour passe donc d'abord par le toucher et le son :

- une vibration quand le lancer est reconnu, deux quand il ne l'est pas, aucune quand le joueur annule ;
- un son au départ de la boule, pendant qu'elle roule, à l'impact, puis pour le résultat, avec une courte vibration quand des quilles tombent ;
- un grand texte (STRIKE !, SPARE !, GOUTTIÈRE !, MISS !) et une barre de puissance qui montre la force du geste ;
- en cas d'échec, l'écran « Lancer non détecté » explique comment réussir le prochain lancer au lieu d'afficher une simple erreur.

== Loi de Fitts et cibles tactiles

La loi de Fitts dit que le temps pour atteindre une cible croît avec la distance et baisse avec sa taille. BowlKing applique ses conséquences :

- de grands boutons, avec une ombre dure et un léger mouvement de pulsation sur l'action principale ;
- chaque cible tactile fait au moins la taille minimale de la plateforme (48 × 48 dp sur Android, 44 × 44 pt sur iOS) ;
- l'action principale de chaque écran est un grand bouton en bas, à portée du pouce, près de la carte de réglages ;
- l'écran est verrouillé en portrait, l'usage le plus courant d'un téléphone.

== Loi de Hick-Hyman et nombre de choix

Le temps de décision augmente avec le nombre de choix. Chaque écran limite donc ses options :

- l'accueil ne propose que trois réglages, chacun avec peu de valeurs (4 nombres de quilles, les frames, un interrupteur pour les barrières) et des valeurs par défaut (10 quilles, 10 frames) ;
- la préparation du lancer ne propose qu'un choix, le poids de la boule, avec une phrase qui explique l'effet de chaque poids ;
- le multijoueur n'apparaît pas du tout, plutôt qu'en option « bientôt disponible ».

== Principes ergonomiques

- *Visibilité de l'état.* Une puce indique toujours la frame et la boule en cours (« Frame 7 : Lancer 2 »). Le tableau des scores est visible pendant la préparation. Le record est affiché sur l'accueil.
- *Prévention des erreurs.* Le bouton retour du système est désactivé pendant la partie et sur l'écran de fin, pour ne jamais perdre une partie par accident. Quitter depuis la préparation demande une confirmation dès qu'une boule a été lancée.
- *Contrôle et annulation.* Le bouton Annuler pendant le lancer revient à la préparation sans compter de boule. Quitter l'application pendant le lancer fait la même chose.
- *Gestion des erreurs.* Sans gyroscope ou accéléromètre, une page dédiée nomme le capteur manquant au lieu de laisser le jeu bloqué. Si un son ou une vibration échoue, le jeu continue sans.
- *Cohérence.* Les mêmes composants (boutons, puces, cartes) et la même piste apparaissent sur tous les écrans. Seul le bouton Accueil est corail, toutes les autres actions principales sont turquoise.

== Contexte de l'utilisateur

L'application s'adapte à son contexte :

- *capteurs* : la visée suit l'orientation du téléphone par rapport à la verticale mesurée au départ, quelle que soit la prise en main, de la main droite ou gauche ;
- *langue* : au premier lancement, le jeu prend la langue du téléphone si c'est l'anglais ou le français, sinon l'anglais ; le choix du joueur est ensuite gardé ;
- *son* : sur iOS, le bouton silencieux est respecté, et la musique se met en pause quand l'application passe en arrière-plan ;
- *appareil* : sans capteur de mouvement, la page dédiée explique pourquoi le jeu ne peut pas être joué.

== Design visuel et accessibilité

Le style « candy » repose sur une palette de huit couleurs, deux polices (Luckiest Guy pour les titres et boutons, Fredoka pour le texte) et des formes arrondies avec une ombre dure. La piste, les quilles, la boule et les collines sont dessinées en code, sans image.

- Les textes en blanc ou jaune sur fond coloré sont réservés aux grands textes à contour. Le petit texte est toujours foncé sur fond clair, pour le contraste.
- Le texte suit la taille choisie dans le système, jusqu'à une limite. Une ligne trop longue (souvent en français) rétrécit au lieu de déborder.
- Aucun écran ne défile : un écran trop petit est réduit en entier.
- Chaque tap donne un léger retour haptique, plus faible que les vibrations du lancer.

== Méthodes de design

- *Maquettes.* Des wireframes ont été dessinés dans le cahier des charges (écran titre, lancer, résultat), puis des maquettes finales de chaque écran, qui servent de référence au code.
- *Références visuelles.* Une planche de référence pour les quilles et la boule, et une pour les nuages.
- *Animations.* Les durées et courbes d'animation sont décrites dans un fichier de référence commun.

#todo[Ajouter les personas et les scénarios d'usage s'ils ont été faits, ou expliquer pourquoi le projet s'est appuyé sur les maquettes seulement.]

= Évaluations

L'évaluation suit les trois étapes du cours : inspecter sans utilisateur, tester avec des utilisateurs, puis mesurer leur ressenti. Le protocole complet est dans `docs/evaluation.md`.

== Tests avec des utilisateurs

- *Participants.* 5 à 8 personnes qui ne connaissent pas l'application, dont au moins une gauchère.
- *Contexte.* Test sur le terrain, debout, avec de la place pour balancer le bras, sur un iPhone et un Android, en version release avec le son.
- *Consigne.* L'observateur lit la tâche et ne donne aucune aide sur la façon de lancer. Il note la réussite, le temps, les hésitations, les erreurs et les commentaires.

#table(
  columns: (auto, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*\#*], [*Tâche*], [*Réussite si*]),
  [T1], [Lancer une partie à 3 quilles et 3 frames], [La partie démarre avec ces réglages],
  [T2], [Choisir une boule lourde et faire son premier lancer], [Le lancer est détecté et le résultat s'affiche],
  [T3], [Viser la quille de gauche et lancer], [La flèche est tournée vers la gauche à la confirmation],
  [T4], [Terminer la partie, puis recommencer], [L'écran de fin s'affiche, puis une nouvelle partie démarre],
  [T5], [Passer l'application dans l'autre langue], [Le texte de l'accueil change de langue],
)

Les mesures suivent les dimensions de la norme ISO 9241-11 : l'efficacité par le taux de réussite, l'efficience par le temps et le nombre de lancers non détectés, la satisfaction par les questionnaires.

== SUS

Le _System Usability Scale_ mesure l'utilisabilité perçue avec dix affirmations notées de 1 à 5. Nous utilisons la version française validée F-SUS (Gronier et Baudet, 2021). Pour les items impairs, on compte la réponse moins 1 ; pour les items pairs, 5 moins la réponse. La somme multipliée par 2,5 donne un score de 0 à 100. Un score au-dessus de 70 est jugé acceptable, sous 50 non acceptable (Bangor et al., 2009).

== UEQ

Le _User Experience Questionnaire_ complète le SUS : dans un jeu, le plaisir et l'originalité comptent autant que la facilité. Il compte 26 paires d'adjectifs opposés, notées de 1 à 7, regroupées en six échelles :

- l'*attractivité*, l'impression générale ;
- la *perspicuité*, l'*efficience* et la *fiabilité*, la qualité pragmatique (apprendre, jouer sans effort, se sentir en contrôle du lancer) ;
- la *stimulation* et la *nouveauté*, la qualité hédonique (plaisir, originalité).

Chaque réponse est ramenée de -3 à +3, puis moyennée par échelle. Une moyenne au-dessus de 0,8 est positive, sous -0,8 négative. Nous utilisons la version française officielle et l'outil d'analyse Excel de ueq-online.org.

== Résultats

#todo[Remplir après les tests : participants, taux de réussite par tâche, temps, score SUS moyen, moyennes UEQ par échelle avec un graphique, problèmes observés avec leur gravité (0 à 4, Nielsen) et la correction proposée.]

== Inspection heuristique

#todo[Faire l'inspection avec les 10 heuristiques de Nielsen (au moins deux évaluateurs), puis lister chaque constat avec l'écran, l'heuristique, la gravité et la correction.]

= Réalisation technique

== Architecture

Le code suit une architecture propre (_Clean Architecture_) en trois couches. Nous reprenons les couches et les dossiers du modèle `flutter_clean_architecture`, sans le paquet lui-même : il a sa propre façon de rafraîchir l'écran, et nous utilisons déjà des Cubits pour cela.

- *Présentation* (`app/`) : thème, traductions, composants partagés, et pour chaque page un widget, un Cubit et un état. Elle affiche l'état et transmet les intentions du joueur.
- *Domaine* (`domain/`) : du Dart pur, sans Flutter. Il contient les entités et leur logique (score, simulation du lancer, détection du geste), les cas d'usage et les repositories abstraits.
- *Données* (`data/` pour le stockage, `device/` pour les capteurs, les vibrations, l'audio et la langue du téléphone) : elles implémentent les repositories du domaine.

Les dépendances vont vers l'intérieur : la présentation dépend du domaine, et les données implémentent le domaine. Seul `main.dart` connaît les implémentations : il construit les repositories et les Cubits globaux et les donne à l'application. Un test peut donc construire l'application avec des faux.

*La règle la plus importante : le repository est la seule porte vers les données.* Aucun widget, Cubit ou cas d'usage ne touche directement aux capteurs ou au stockage. Il reçoit un repository abstrait par son constructeur. Seules les _data sources_ parlent au monde extérieur.

#figure(
  image("diagrams/architecture-diagram.svg", width: 100%),
  caption: [Diagramme d'architecture : les couches, chaque page avec son Cubit et son état, et le sens des dépendances.],
)

#figure(
  image("diagrams/class-diagram.svg", width: 100%),
  caption: [Diagramme de classes du domaine : entités, cas d'usage et repositories abstraits.],
)

#figure(
  image("diagrams/state-diagram.svg", width: 100%),
  caption: [Diagramme d'états : les états de chaque Cubit et la navigation entre les pages.],
)

== Gestion de l'état

Chaque page a son Cubit (`flutter_bloc`). Le widget appelle une méthode, le Cubit émet un nouvel état immuable (`Equatable`), et le widget se reconstruit. Deux Cubits sont globaux : `LocaleCubit` pour la langue et `AudioCubit` pour les sons et la musique.

La partie est une seule page, `GamePage`, dont `GameCubit` choisit la vue : préparation, lancer, résultat ou lancer non détecté. Ainsi, le bouton retour ne peut pas sauter en arrière au milieu d'un lancer. `GameCubit` est le seul endroit qui calcule le score.

== Détection du lancer

C'est la partie la plus délicate du projet. Le gyroscope ne mesure que la rotation du téléphone, pas son déplacement. L'axe de rotation d'un lancer dépend donc de la façon dont le joueur tient le téléphone : écran vers la jambe, le lancer apparaît sur un axe, écran vers le haut sur un autre.

La détection, dans `ThrowDetection.evaluateSwing`, est une fonction pure testée avec de fausses mesures :

+ *Calibration.* Le joueur tient le téléphone immobile. L'accéléromètre donne la verticale, qui sert de référence pour la visée.
+ *Visée.* `ThrowAim` intègre les mesures du gyroscope pour suivre le cap du téléphone autour de cette verticale, limité à 30 degrés de chaque côté. Le joueur confirme, et le cap est figé.
+ *Geste.* Un lancer est un mouvement en arrière (au-dessus de 3 rad/s), puis un mouvement plus fort dans l'autre sens (au-dessus de 5 rad/s) dans les 1 200 ms. L'axe du lancer est déduit du mouvement en arrière, donc une rotation rapide du poignet au lâcher n'est pas prise pour le lancer, et les deux mains fonctionnent.
+ *Vitesse.* La vitesse retenue est le pic du mouvement vers l'avant, mesuré jusqu'à une baisse durable ou une limite de capture.
+ *Fin.* Sans geste de lancer après 5 000 ms, le lancer est « non détecté ». Une erreur de capteur, ou aucune mesure dans un court délai, signifie que le capteur manque.

Le repository `ThrowDetectorRepository` cache tout cela derrière trois méthodes : chercher les capteurs manquants, détecter un lancer, annuler. Les flux des capteurs restent dans la data source, et chaque abonnement est annulé à la fin.

== Simulation et score

`ThrowResult.simulateThrow` transforme le lancer en quilles tombées. C'est une fonction pure qui reçoit un générateur aléatoire, donc les tests peuvent fixer le hasard. Le domaine calcule la ligne de la boule, la puissance, les quilles touchées sur le passage, puis les chaînes de quilles qui tombent vers l'arrière.

Le score est calculé par l'entité `Scorecard`, avec les entités `Frame` : marques de chaque boule, totaux qui restent vides tant qu'un strike ou un spare attend ses bonus, dernière frame avec boules bonus.

== Animation

`ThrowAnimation` dessine en Canvas la boule qui roule, les quilles qui tombent et le texte du résultat. Elle ne décide rien : `GameCubit` lui donne les quilles et la boule. La vue Résultat joue les sons et la vibration d'impact depuis les rappels de l'animation, pour rester synchronisée. Un aperçu (`preview/throw_animation_preview.dart`) joue des lancers d'exemple hors du jeu, ce qui a permis de régler l'animation sans faire de vrais lancers.

== Langues

Tous les textes viennent des fichiers ARB, en anglais américain et en français de Suisse romande, générés par `flutter gen-l10n`. Le cas d'usage `ResolveLocale` porte la règle du premier lancement. Les composants partagés sont testés dans les deux langues.

== Gestion des erreurs et des exceptions

- Les Cubits attrapent les erreurs des repositories et émettent un état d'erreur, sauf quand l'échec ne bloque pas le joueur : un son ou une vibration qui échoue est ignoré, et le jeu continue.
- Chaque attente a un délai maximal, et chaque abonnement est annulé.
- Après chaque `await`, le code vérifie que le Cubit ou le widget existe encore.
- Le record n'est enregistré que s'il est strictement plus grand. Si l'enregistrement échoue, l'écran de fin s'affiche quand même. Un record illisible s'affiche comme 0.
- La perte d'un capteur pendant le lancer mène à la page « Aucun capteur de mouvement ».

== Qualité et méthode de travail

- *Tests.* La logique du domaine a des tests unitaires (score, simulation, détection avec de fausses mesures, règle du record). Les Cubits sont testés avec `bloc_test` et des faux écrits à la main. Les composants partagés ont des tests de widgets en anglais et en français. Le projet compte plus de 300 tests.
- *Contrôles automatiques.* `scripts/check.sh` lance l'orthographe (`cspell`), la fin de fichier, le formatage, l'analyse statique et les tests. Un _hook_ Git le lance avant chaque commit.
- *Faux capteurs.* Les simulateurs n'ont pas de capteurs de mouvement. Des options de lancement (`FAKE_GYROSCOPE`, `FAKE_ACCELEROMETER`, `FAKE_THROW_DETECTION`) simulent chaque capteur et le résultat du lancer en mode debug. La version release les ignore.
- *Git.* Une branche par écran ou par tâche, une _pull request_ relue par un membre de l'équipe avec des captures, puis un _squash merge_ dans `main`. Les messages de commit suivent gitmoji.
- *Documentation.* Les spécifications, les règles du jeu, le design, l'architecture et les diagrammes sont dans `docs/` et servent de référence commune. Les questions ouvertes sont dans `TODO.md`.
- *Assistance IA.* Un agent IA de programmation a été utilisé, encadré par un fichier d'instructions qui impose l'architecture, les tests et les conventions du projet.

#todo[Vérifier et compléter la description de l'usage de l'IA (outils, rôle, limites), à mentionner comme aide extérieure.]

== Problèmes rencontrés et solutions

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Problème*], [*Solution*]),
  [L'axe du lancer dépend de la prise en main : le même geste apparaît sur l'axe z écran vers la jambe et sur l'axe x écran vers le haut. La vitesse seule (9 à 11 rad/s dans tous les cas) ne distingue pas un lancer d'un autre mouvement.],
  [L'axe est déduit du mouvement en arrière, puis le lancer est un mouvement plus fort dans l'autre sens sur cet axe.],
  [Les simulateurs n'ont ni gyroscope ni accéléromètre.],
  [Des repositories factices, activés par des options de lancement en debug, simulent chaque capteur et le résultat du lancer.],
  [Une courbe par rotation du poignet, comme dans _Wii Sports_, a été essayée. Le gyroscope donne l'ampleur de la rotation mais pas un sens fiable pour toutes les prises.],
  [La courbe a été abandonnée : la trajectoire est droite, et la visée se fait avant le geste.],
  [Une trajectoire visée au centre partait parfois de côté, à cause d'un décalage aléatoire.],
  [Le décalage aléatoire a été retiré. Les gouttières restent atteignables en visant vers un bord.],
  [Viser et lancer en même temps rendait la direction imprévisible.],
  [La visée est devenue une étape séparée avec calibration, flèche et confirmation. Le cap est figé avant le geste.],
  [Les vibrations ne fonctionnaient pas sur iOS, puis la musique et le retour des taps posaient problème sur Android.],
  [Corrections dédiées par plateforme (iOS : retour haptique natif ; Android : courte vibration).],
  [Une boule lourde était toujours le meilleur choix.],
  [Une boule plus lourde demande maintenant un geste plus fort pour la pleine puissance, et la puissance réduit la chance de chaîne.],
)

#todo[Compléter avec les problèmes rencontrés par chacun (par exemple la signature iOS, le démarrage sur Fairphone, le besoin de deux gestes sur iPhone).]

== Conclusion technique

L'architecture en couches a tenu sur tout le projet : la détection, la simulation et le score sont du Dart pur, testés sans téléphone, et les capteurs restent derrière une interface qu'on peut remplacer par un faux. Cela a permis d'avancer sur simulateur et de régler les règles par des tests. La partie la plus incertaine reste le réglage des seuils de détection, qui ne peut se faire que sur de vrais téléphones et avec de vrais joueurs.

== Auto-critique

*Points forts*

- Séparation nette entre présentation, domaine et données, avec une seule porte vers les capteurs et le stockage.
- Logique de jeu pure et testée, y compris la détection avec de fausses mesures.
- Contrôles automatiques avant chaque commit et relecture de chaque _pull request_.
- Interface entièrement traduite et sans texte en dur hors des fichiers ARB et du thème.

*Points faibles*

- Les seuils de détection et les valeurs d'équilibre du lancer sont encore des brouillons, réglés sur peu de téléphones.
- Les échecs non bloquants sont attrapés avec `catch (_)`, ce qui peut aussi cacher de vrais bugs.
- Certaines tailles et durées ont été choisies à l'œil et ne sont pas encore validées sur téléphone.
- Le lancement sur Android n'est pas encore documenté.
- Quelques captures de référence ne correspondent plus à l'application.

#todo[Valider et compléter l'auto-critique en équipe.]

= Conclusion

#todo[Bilan du projet : objectifs atteints, ce qui manque (multijoueur), ce que l'équipe a appris, suites possibles.]

= Manuel d'utilisation

== Installer

Le jeu demande un téléphone Android ou iOS avec un gyroscope et un accéléromètre. Depuis le dossier `game/`, avec Flutter installé :

```bash
flutter pub get
flutter devices
flutter run -d <id-du-téléphone> --release
```

Sur iPhone, il faut activer le mode développeur et faire confiance au profil de développeur dans les réglages. Le `README.md` du dépôt détaille l'installation sur iPhone, sans câble et sur simulateur.

== Jouer

+ Sur l'accueil, choisir le nombre de quilles et de frames, les barrières et la langue, puis toucher *Jouer*.
+ Choisir le poids de la boule, puis toucher *Lance !*.
+ Tenir le téléphone confortablement et immobile jusqu'à ce que la flèche s'éclaire.
+ Tourner le téléphone pour orienter la flèche, puis toucher *Confirmer la visée*.
+ Balancer le bras en arrière, puis en avant, en tenant bien le téléphone. Une vibration confirme le lancer, deux vibrations demandent de réessayer.
+ Regarder le résultat, puis toucher *Lancer suivant* ou *Frame suivante*.
+ À la fin, toucher *Rejouer* ou *Accueil*.

Pendant le lancer, *Annuler* revient à la préparation sans compter la boule.

#pagebreak()

= Annexes

== A. Cahier des charges original

Le cahier des charges original est fourni avec le projet (`docs/specs.pdf`).

#todo[Insérer le PDF du cahier des charges, ou ses pages en image.]

== B. Planning avant et après

#table(
  columns: (auto, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Date*], [*Prévu*], [*Réalisé*]),
  [14.09.2026], [Formation de l'équipe, concept], [Premier commit, brouillon des spécifications (15.09)],
  [21.09 au 05.10], [Spécifications, validation], [Spécifications en PDF, modèle d'architecture (03.10)],
  [12.10.2026], [Mise en place Flutter, Canvas], [Dépendance `sensors_plus` (06.10)],
  [19.10.2026], [Squelette de navigation], [Maquettes des écrans (26.10)],
  [26.10.2026], [Logique de jeu, configuration du lancer], [Base de l'application, animation du lancer, détection au gyroscope (30.10)],
  [02.11.2026], [Règles de score], [Docs d'architecture, accueil et réglages, splash, sons et musique (02 au 05.11), préparation du lancer avec le score (06.11)],
  [09.11.2026], [Gyroscope, vibrations], [Vibrations et corrections iOS et Android (07 au 09.11), écrans lancer, résultat et non détecté (11.11)],
  [16.11.2026], [Animation, record, boucle complète], [Écran de fin de partie (16.11)],
  [23.11.2026], [Finitions UX, langues], [Visée sur la piste, équilibre des boules, barre de puissance (23 et 24.11)],
  [30.11.2026], [Gestion des erreurs, tests internes], [Calibration visible (01.12), protocole d'évaluation],
  [07.12.2026], [Multijoueur (optionnel)], [Non réalisé],
  [14 au 21.12], [Corrections, finitions], [],
  [04.01.2027], [Rapport, démo], [],
)

#todo[Compléter la colonne Réalisé jusqu'au rendu.]

== C. Bugs connus

Points encore ouverts au moment de la rédaction, tirés de `TODO.md` :

- Sur un Fairphone 6, un premier lancement avec l'écran verrouillé a affiché « Aucun capteur de mouvement » alors que les capteurs existent.
- Sur iPhone, un joueur a dû faire deux gestes pour qu'un lancer soit détecté. La cause n'est pas encore reproduite.
- La barre de puissance ne bouge qu'une fois le geste reconnu comme lancer, donc elle part d'environ la moitié.
- MISS ! a le même aspect et le même son que GOUTTIÈRE !.
- Sans barrières, la boule sort de la piste mais aucune gouttière n'est dessinée.

#todo[Mettre à jour la liste juste avant le rendu.]

== D. Dépendances

Voir le tableau du chapitre Introduction. Toutes les versions sont dans `game/pubspec.yaml`.

== E. Aides extérieures et sources

- Brooke, J. (1996). SUS: A "quick and dirty" usability scale. In _Usability Evaluation in Industry_, 189-194.
- Gronier, G. et Baudet, A. (2021). Psychometric Evaluation of the F-SUS. _International Journal of Human-Computer Interaction_, 37(16), 1571-1582.
- Bangor, A., Kortum, P. et Miller, J. (2009). Determining what individual SUS scores mean. _Journal of Usability Studies_, 4(3), 114-123.
- Laugwitz, B., Held, T. et Schrepp, M. (2008). Construction and evaluation of a user experience questionnaire. _USAB 2008_, LNCS 5298, 63-76.
- UEQ, questionnaire et outils : https://www.ueq-online.org/
- Rizzotti-Kaddouri, A. _Interaction & Evaluation_, support de cours MA_AdMoApp.
- Documentation Flutter et pub.dev pour chaque paquet utilisé.

#todo[Ajouter les autres aides (articles, tutoriels, discussions, outils d'IA).]
