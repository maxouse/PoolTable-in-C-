#include "VectorN.h"
#include <iostream>
#include <cmath>


// Permet de faire des vecteurs x,y et potentiellement de dimension supérieure et des faire des calculs avec plus simplement qu'avec std::vector
using namespace std;

// Constructeur
VectorN::VectorN(int n) {
    taille = (n > 0) ? n : 2;
    tab = new double[taille];
    for (int i = 0; i < taille; i++) {
        tab[i] = 0.0;
    }
}

// Destructeur
VectorN::~VectorN() {
    if (tab != nullptr) {
        delete[] tab;
        tab = nullptr;
    }
}

// Constructeur de recopie
VectorN::VectorN(const VectorN& other) {
    taille = other.taille;
    tab = new double[taille];
    for (int i = 0; i < taille; i++) {
        tab[i] = other.tab[i];
    }
}

// Opérateur d'affectation
VectorN& VectorN::operator=(const VectorN& other) {
    if (this != &other) { // Test d'auto-référence [cite: 1030]
        delete[] tab;      // On libère l'ancienne mémoire [cite: 1031]
        taille = other.taille;
        tab = new double[taille]; // On en alloue une nouvelle [cite: 1033]
        for (int i = 0; i < taille; i++) {
            tab[i] = other.tab[i];
        }
    }
    return *this;
}

// Accès sécurisé aux éléments
double& VectorN::operator[](int i) {
    if (i >= 0 && i < taille) {
        return tab[i];
    }
    return tab[0];
}

//affichage du contenu du vecteur
void VectorN::affiche() const {
    cout << "(";
    for (int i = 0; i < taille; i++) {
        cout << tab[i] << (i == taille - 1 ? "" : ", ");
    }
    cout << ")" << endl;
}
//norme euclidienne du vecteur
double VectorN::getNorm() {
    double s = 0.0 ;
    for (int i=0; i<taille;i++){
        s+= tab[i]*tab[i];
    }
    s= sqrt(s);
    return s ;
}

VectorN VectorN::operator*(double scalar) const {
    VectorN v(taille);
    for (int i = 0; i < taille; i++){
        v.tab[i] = this->tab[i] * scalar;
    }
    return v;
}

VectorN VectorN::operator+(const VectorN& v) const {
    // On crée un nouveau vecteur de même taille pour stocker le résultat
    VectorN result(taille);
    for (int i = 0; i < taille; i++) {
        result.tab[i] = this->tab[i] + v.tab[i];
    }
    return result; // On retourne l'objet par valeur
}

double VectorN::getY() const {
    if (taille >= 2) {
        return tab[1];
    }
    return 0.0; // Valeur par défaut si le vecteur est trop petit
}

VectorN VectorN::operator-(const VectorN& v) const {
    VectorN diff(taille);
    for (int i = 0; i< taille; i++){
        diff.tab[i]= this->tab[i] - v.tab[i];
}
    return diff;
}

