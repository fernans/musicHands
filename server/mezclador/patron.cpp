#include "patron.h"

#include <stdio.h>
#include <stdlib.h>
#include <iostream>
#include <fstream>

using namespace std;

Patron::Patron() {};
Patron::~Patron() {
    delete moments;
};

bool Patron::load(std::string url) {

    delete moments;

    string line;
    long numero;
    bool correcto=true;
    // abir archivo
    ifstream myfile (url.c_str());
    if (!myfile.is_open()) return false;

    // leer numero de "momentos" indicados en el archivo
    getline(myfile, line);
    numero = atol(line.c_str());
    maxIndex=numero;
    cout << "(" << numero << ") " << maxIndex << endl;

    // preparar array de momentos
    moments=new unsigned long[maxIndex];

    // leer tantos momentos como se indicaban
    unsigned long i;
    for (i=0;i<maxIndex && myfile.good();i++) {
        // leer momento
        getline(myfile,line);
        numero=atol(line.c_str());
        moments[i]=numero;
        cout << numero << endl;
    }

    if (i<maxIndex) correcto=false;

    // cerrar archivo
    myfile.close();

    currentIndex=0;

    return correcto;
};

bool Patron::checkNextMoment(unsigned long current) {
        if (currentIndex<maxIndex && moments[currentIndex] == current) {
            currentIndex++;
            return true;
        } else return false;
};
