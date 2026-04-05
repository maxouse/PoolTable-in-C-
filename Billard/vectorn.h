#ifndef VECTORN_H
#define VECTORN_H


class VectorN {
private:
    double* tab;      // Pointeur vers le début du tableau dynamique
    int taille;

public:
    VectorN(int n = 2);                    // Constructeur avec taille par défaut
    VectorN(const VectorN& other);         // Constructeur de recopie
    ~VectorN();                            // Destructeur

    // Opérateurs surchargés
    VectorN& operator=(const VectorN& other);
    VectorN operator+(const VectorN& v) const;
    VectorN operator*(double scalar)  const;
    VectorN operator-(const VectorN &v) const;

    double& operator[](int i);                // Accès aux éléments

    // Méthodes utilitaires
    int getTaille() const {return taille;}
    void affiche() const;
    double getNorm();
    double getX() const {return tab[0];}
    double getY() const;
};

#endif
