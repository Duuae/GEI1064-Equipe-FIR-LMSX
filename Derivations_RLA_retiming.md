# Derivations A1 → A2 → A3 (brouillon pour le rapport, données provisoires)

Notation : N = 5, µ = 0.25, x(n) = [x(n) … x(n−4)]ᵀ, w(n) = [w0 … w4]ᵀ, Fix16,14.
Tm = temps d'un multiplieur, Ta = temps d'un additionneur/soustracteur (un seul additionneur en série à la fois, chaîne de 4 additionneurs pour la somme des 5 produits).
À confirmer avec le chapitre 10 du cours et Shanbhag–Parhi.

## 1. A1 : FIR-LMS de base
y(n) = wᵀ(n)x(n) ; e(n) = d(n) − y(n) ; w(n+1) = w(n) + µ e(n) x(n).

Dépendance : w(n) → y(n) → e(n) → w(n+1). Une seule boucle récursive contenant un seul délai (le registre w).

## 2. Iteration bound
Boucle de A1 : multiplieur (w·x) → chaîne de 4 additionneurs → soustracteur e → décalage µ (gratuit, câblage) → multiplieur (g·x) → additionneur de mise à jour → registre w.
- Temps de la boucle = 2·Tm + 6·Ta ; délais dans la boucle = 1.
- **T∞(A1) = (2·Tm + 6·Ta) / 1 = 2·Tm + 6·Ta.**

A2 : D1 = 5 délais sur le chemin e/x de la mise à jour, D2 = 3 délais sur les poids du filtre.
- Grande boucle : mêmes opérateurs, délais = 1 + D2 + D1 = 9 → (2·Tm + 6·Ta)/9.
- Boucle d'accumulation du poids (w + terme) : Ta / 1 délai.
- **T∞(A2) = max( Ta , (2·Tm + 6·Ta)/9 ).**
Exemple d'ordre de grandeur (hypothèse : Tm = 2·Ta) : T∞(A1) = 10·Ta, T∞(A2) = max(1, 10/9)·Ta ≈ 1,11·Ta, soit une réduction théorique d'environ 89 %.
La mesure Vivado (−33 % pour A1→A2) est plus faible : le chemin critique de A2 n'est plus la boucle mais le chemin sans registre multiplieurs → additionneurs → soustracteur (c'est ce que le retiming corrige).
Retiming : ne change pas T∞ (somme des temps et des délais par boucle inchangée) → T∞(A3) = T∞(A2).

## 3. Relaxed look-ahead (A1 → A2)
Idée : au lieu de la récurrence exacte, on introduit des délais supplémentaires approchés (look-ahead « relâché », LA = 1) :
- e(n) = d(n) − wᵀ(n − D2) x(n)  (filtre avec poids vieux de D2 échantillons)
- w(n+1) = w(n) + µ e(n − D1) x(n − D1)  (mise à jour avec erreur et entrée retardées de D1)
C'est un LMS à gradient retardé : la direction de mise à jour est légèrement périmée, ce qui ralentit un peu la convergence mais ouvre des délais dans la boucle pour pouvoir pipeliner.
Choix D1 = 5, D2 = 3 : D1 sert à enfiler les registres entre l'erreur et la mise à jour, D2 à enfiler le chemin filtre.
Comparaison LA (flottant, mêmes données) : LA=1 → Ge 24,97 dB ; LA=2 → 22,9 dB ; LA=3 → 21,9 dB ; A1 → 24,4 dB. On garde LA = 1 (le meilleur).
Mesures (virgule fixe) : Ge(A1) = 24,24 dB ; Ge(A2) = 24,97 dB ; MSE fin ≈ 1,179e−4 pour les deux.
**Δw(A1, A2) = ‖w_A1 − w_A2‖₂ = 0,004256** à n = 2000 (fichier A1_A2_delta_w.csv pour toute la trajectoire).
Poids finaux : A1 = [1,670959 −0,078369 0,369507 −0,095825 0,059937] ; A2 = [1,672424 −0,075500 0,370300 −0,095093 0,062500].
A2 n'est donc pas identique à A1 : c'est une approximation numérique, justifiée par le gain en fréquence.

## 4. Retiming (A2 → A3)
Fonction de retiming r(v) (Leiserson–Saxe), nouveau poids d'arête : w_r(u→v) = w(u→v) + r(v) − r(u).
Groupes de nœuds :
- r = 0 : entrées x, d, ligne à retard de x, registres de poids, multiplieurs filtre (Mf0..Mf4), multiplieur de mise à jour, additionneur de mise à jour, registre w.
- r = 1 : chaîne d'additionneurs (somme) et conversion de y.
- r = 2 : soustracteur e, décalage µ (g).
Coupes : coupe 1 entre multiplieurs et additionneurs (registres PR, +1 délai sur 5 arêtes) ; coupe 2 entre y et le soustracteur e (registre RCy, +1 délai).
Conséquences : d est retardé de 2 (arête d → Sub_e : 0 + 2 − 0 = 2) ; la chaîne de délais de g vers le multiplieur de mise à jour passe de 5 à 5 + 0 − 2 = 3.
Légalité : tous les w_r ≥ 0 (min = 3 sur g, 0 ailleurs sans changement négatif) ; somme des délais sur la boucle de mise à jour inchangée : 1 + 3 + (3 + 2) = 9 ✓.
Latence : y et e apparaissent avec 2 cycles de retard ; les poids ne sont pas décalés (r = 0).
Équivalence A2 ≡ A3 : démontrée par construction (retiming) et vérifiée : écart 0 sur y et e après décalage de 2, poids identiques sur 2000 échantillons.

## 5. Gains séparés (VHDL-Vivado, xc7k160tfbg676-3, 10 ns, données provisoires)
G_CP = 100·(Tcp,avant − Tcp,après)/Tcp,avant ; G_f = 100·(f,après − f,avant)/f,avant.
| Étape | Tcp avant → après (ns) | G_CP | G_f |
|---|---|---|---|
| RLA A1→A2 | 22,555 → 15,111 | 33,0 % | 49,3 % |
| Retiming A2→A3 | 15,111 → 8,928 | 40,9 % | 69,3 % |
| Total A1→A3 | 22,555 → 8,928 | 60,4 % | 152,6 % |
Migration du chemin critique : A1 boucle w→w ; A2 DSP → registre ge (chemin d'erreur) ; A3 additionneurs (ssum → rcy_reg).
