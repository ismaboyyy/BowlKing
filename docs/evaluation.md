# Évaluation de l'utilisabilité et de l'UX

Protocole de test utilisateur de BowlKing, avec deux questionnaires remplis juste après la partie :

- **SUS**, pour l'utilisabilité perçue (efficacité, efficience, satisfaction selon ISO 9241-11).
- **UEQ**, pour l'expérience utilisateur, qui compte autant que l'utilisabilité dans un jeu.

## Protocole

- **Participants :** 5 à 8 personnes qui ne connaissent pas l'app, avec au moins une personne gauchère. On note l'âge, le téléphone, et si la personne a déjà joué au bowling de Wii Sports.
- **Contexte :** test sur le terrain, debout, avec assez de place pour balancer le bras, sur un iPhone et un Android, en release, son activé. Langue : celle du participant.
- **Consigne :** on lit la tâche, puis on ne donne aucune aide sur la façon de lancer. L'observateur note la réussite, le temps, les hésitations, les erreurs et les commentaires à voix haute.
- **Ordre :** les tâches, puis le SUS, puis l'UEQ, puis un court entretien (ce qui a plu, ce qui a gêné).

### Tâches

| # | Tâche lue au participant | Réussite si |
| --- | --- | --- |
| T1 | Lance une partie à 3 quilles et 3 frames. | La partie démarre avec ces réglages |
| T2 | Choisis une boule lourde et fais ton premier lancer. | Le lancer est détecté et le résultat s'affiche |
| T3 | Vise la quille de gauche et lance. | La flèche est tournée vers la gauche au moment de confirmer la visée |
| T4 | Termine la partie, puis recommence. | L'écran de fin s'affiche, puis une nouvelle partie démarre |
| T5 | Passe l'app dans l'autre langue. | Le texte de l'accueil change de langue |

### Mesures par tâche

| Participant | Tâche | Réussite (oui / non / avec aide) | Temps | Lancers non détectés | Erreurs et hésitations | Commentaire |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | T1 | | | | | |

- **Efficacité :** taux de réussite par tâche (par exemple, 4 réussites sur 5 = 80 %).
- **Efficience :** temps par tâche et nombre de lancers non détectés avant un lancer détecté.

## SUS (System Usability Scale)

Version française validée F-SUS (Gronier et Baudet, 2021). Échelle de 1 (pas du tout d'accord) à 5 (tout à fait d'accord). Dans les phrases, « ce système » désigne le jeu BowlKing.

| # | Affirmation |
| --- | --- |
| 1 | Je voudrais utiliser ce système fréquemment. |
| 2 | Ce système est inutilement complexe. |
| 3 | Ce système est facile à utiliser. |
| 4 | J'aurais besoin du soutien d'un technicien pour être capable d'utiliser ce système. |
| 5 | Les différentes fonctionnalités de ce système sont bien intégrées. |
| 6 | Il y a trop d'incohérences dans ce système. |
| 7 | La plupart des gens apprendront à utiliser ce système très rapidement. |
| 8 | Ce système est très lourd à utiliser. |
| 9 | Je me suis senti·e très confiant·e en utilisant ce système. |
| 10 | J'ai eu besoin d'apprendre beaucoup de choses avant de pouvoir utiliser ce système. |

**Calcul :**
1. Pour les items impairs, on prend la réponse moins 1.
2. Pour les items pairs, on prend 5 moins la réponse.
3. On additionne les 10 valeurs et on multiplie par 2,5. On obtient un score de 0 à 100.

Le fichier Excel du cours (`SUS for Precision.xlsx`) fait ce calcul, avec une colonne par participant. Le score du produit est la moyenne des participants.

**Lecture (Bangor et al., 2009) :** 25 = la pire imaginable, 35,7 = mauvaise, 50,9 = acceptable, 71,4 = bonne, 85,5 = excellente, 90,9 = la meilleure imaginable. Un score sous 50 est jugé non acceptable, et un score au-dessus de 70 acceptable.

## UEQ (User Experience Questionnaire)

Version française officielle (traduction d'Alain Tuor, ueq-online.org). 26 paires d'adjectifs opposés, notées de 1 à 7. Le terme positif est tantôt à gauche, tantôt à droite : on garde cet ordre tel quel sur la feuille donnée aux participants.

| # | Gauche (1) | Droite (7) | Échelle |
| --- | --- | --- | --- |
| 1 | Agaçant | Agréable | Attractivité |
| 2 | Incompréhensible | Compréhensible | Perspicuité |
| 3 | Moderne | Sans fantaisie | Nouveauté |
| 4 | Appropriation simple | Appropriation compliquée | Perspicuité |
| 5 | Apporte de la valeur | Peu de valeur ajoutée | Stimulation |
| 6 | Ennuyeux | Captivant | Stimulation |
| 7 | Inintéressant | Intéressant | Stimulation |
| 8 | Imprévisible | Prévisible | Fiabilité |
| 9 | Rapide | Lent | Efficience |
| 10 | Original | Conventionnel | Nouveauté |
| 11 | Rigide | Facilitant | Fiabilité |
| 12 | Bien | Médiocre | Attractivité |
| 13 | Compliqué | Simple | Perspicuité |
| 14 | Repoussant | Attractif | Attractivité |
| 15 | Habituel | Avant-gardiste | Nouveauté |
| 16 | Désagréable | Agréable | Attractivité |
| 17 | Sécurisant | Insécurisant | Fiabilité |
| 18 | Stimulant | Soporifique | Stimulation |
| 19 | Répond aux attentes | Ne répond pas aux attentes | Fiabilité |
| 20 | Inefficace | Efficace | Efficience |
| 21 | Clair | Déroutant | Perspicuité |
| 22 | Non pragmatique | Pragmatique | Efficience |
| 23 | Sobre | Surchargé | Efficience |
| 24 | Attrayant | Rébarbatif | Attractivité |
| 25 | Sympathique | Inamical | Attractivité |
| 26 | Conservateur | Innovant | Nouveauté |

**Échelles :**
- L'**attractivité** donne l'impression générale.
- La **perspicuité**, l'**efficience** et la **fiabilité** forment la qualité pragmatique : apprendre, jouer sans effort inutile, se sentir en contrôle du lancer.
- La **stimulation** et la **nouveauté** forment la qualité hédonique : plaisir, originalité.

**Calcul :**
1. On ramène chaque réponse de -3 à +3. Si le terme positif est à droite, la valeur est la réponse moins 4. S'il est à gauche (items 3, 4, 5, 9, 10, 12, 17, 18, 19, 21, 23, 24 et 25), la valeur est 4 moins la réponse.
2. Le score d'une échelle est la moyenne de ses items, puis la moyenne sur les participants.

L'outil Excel officiel (Data Analysis Tools sur ueq-online.org) fait ce calcul. Il ajoute les intervalles de confiance, la cohérence des réponses et la comparaison au benchmark.

**Lecture :** une moyenne au-dessus de 0,8 est positive, une moyenne entre -0,8 et 0,8 est neutre, et une moyenne sous -0,8 est négative.

## Résultats

TODO: à remplir après les tests avec les participants.

| Mesure | Résultat |
| --- | --- |
| Participants | |
| Taux de réussite T1 à T5 | |
| Score SUS moyen | |
| UEQ : attractivité, perspicuité, efficience, fiabilité, stimulation, nouveauté | |
| Problèmes observés, avec gravité de 0 à 4 (Nielsen) et correction proposée | |

## Sources

- Brooke, J. (1996). SUS: A "quick and dirty" usability scale. In *Usability Evaluation in Industry*, 189-194.
- Gronier, G. et Baudet, A. (2021). Psychometric Evaluation of the F-SUS: Creation and Validation of the French Version of the System Usability Scale. *International Journal of Human-Computer Interaction*, 37(16), 1571-1582.
- Bangor, A., Kortum, P. et Miller, J. (2009). Determining what individual SUS scores mean: Adding an adjective rating scale. *Journal of Usability Studies*, 4(3), 114-123.
- Laugwitz, B., Held, T. et Schrepp, M. (2008). Construction and evaluation of a user experience questionnaire. *USAB 2008*, LNCS 5298, 63-76.
- UEQ, questionnaire, manuel et outils d'analyse : https://www.ueq-online.org/
