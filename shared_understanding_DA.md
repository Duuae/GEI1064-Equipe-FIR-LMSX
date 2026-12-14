# Fiche de compréhension partagée — DA

**Membre :** Douae Afroukh (DA)

## 1. Quelle est la principale limitation de A1 ?

Dans A1, la principale limite est la boucle de rétroaction de l'algorithme LMS. Le calcul part des poids w(n), passe par les multiplications et les additions du filtre pour obtenir y(n), puis l'erreur e(n), et revient à la mise à jour des poids w(n+1). Cette longue boucle ne contient qu'un seul délai; elle devient donc le chemin critique. Le rapport mesure Tcp = 22,555 ns, soit 54 niveaux logiques, et la contrainte d'horloge de 10 ns n'est pas respectée (WNS = −12,555 ns).

## 2. Qu'est-ce qui change entre A1 et A2 ?

Entre A1 et A2, on applique le relaxed look-ahead avec D1 = 5 et D2 = 3. Le calcul du filtre utilise des poids retardés de trois échantillons et la mise à jour utilise une erreur et une entrée retardées de cinq échantillons. Ces délais supplémentaires allongent la boucle et permettent de mieux répartir le calcul. En contrepartie, la mise à jour est un peu retardée et l'algorithme est légèrement approximé. Le chemin critique diminue de 22,555 ns à 15,111 ns, soit un gain de 33,0 %. La convergence reste comparable : Ge passe de 24,24 dB à 24,97 dB.

## 3. Qu'est-ce qui change entre A2 et A3 ?

Entre A2 et A3, on conserve le relaxed look-ahead et on applique un cut-set retiming. Des registres sont déplacés/ajoutés à deux endroits : entre les multiplieurs et les additionneurs, puis entre le calcul de y et le soustracteur qui calcule e. Cela découpe le long chemin combinatoire et équilibre mieux les délais. Les sorties y et e sont retardées de deux cycles, mais les résultats restent identiques à A2 après ce décalage. Tcp passe de 15,111 ns à 8,928 ns, soit un gain de 40,9 %, et A3 respecte la contrainte de 10 ns.

## 4. Quel résultat chiffré soutient le plus la recommandation ?

Le résultat le plus convaincant est le gain total sur le chemin critique entre A1 et A3 : il passe de 22,555 ns à 8,928 ns, soit une réduction de 60,4 %. A3 atteint aussi une fréquence maximale de 112,0 MHz et une marge WNS positive de +1,072 ns, alors que A1 échoue à la contrainte de 10 ns. La validation montre en plus zéro écart sur y et e après le décalage de deux cycles, avec des poids identiques. Source : rapport, sections 6 et 7, pages 7 à 9.

## 5. Qu'a apporté ma proposition indépendante à la décision finale ?

Ma contribution documentée porte surtout sur le VHDL des architectures A0 à A3 et leurs simulations GHDL/xsim, la synthèse Vivado et l'analyse du timing et des ressources. J'ai également travaillé sur la comparaison du HDL généré par Model Composer avec le VHDL, ainsi que sur l'étude de précision qui mène au choix P1_ROUND_SAT (14 bits, Q2.12).

Le rapport indique qu'un seul candidat indépendant est documenté : C1, qui correspond à A3 avec relaxed look-ahead et retiming à deux coupes. Les candidats C2 et C3 ne sont pas encore renseignés. Je ne peux donc pas attribuer à ma contribution un candidat C2 ou C3 qui n'apparaît pas dans les preuves du rapport.

## Cas de vérification d'équipe ayant modifié ou renforcé une décision

Le rapport attribue à Walid Ben Yahia la vérification des simulations VHDL, des résultats de synthèse Vivado, de la comparaison Model Composer/VHDL et de l'étude de précision que j'ai réalisées. Cette vérification croisée est le contrôle prévu par la répartition des tâches. Le rapport présente aussi la contre-vérification Model Composer : elle conserve la tendance A1 > A2 > A3 et des gains proches, même si les délais absolus diffèrent.
