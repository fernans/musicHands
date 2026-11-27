
#include <iostream>
#include <sstream>
#include <string>

#include <limits.h>


#include "wav.h"
#include "patron.h"

using namespace std;

const string PATH_TEMP="temp/";
const string PATH_OUTPUT="output/";

int main(int argc, char* argv[])
{
    // mostrar argumentos
    //*
    cout << "Argumentos: " << argc << endl;
    for (int i=0;i<argc;i++) {
        cout << "(" << i << ") " << std::string(argv[i]).c_str() << endl;
    }
    // 0=cmd
    // 1=file voz (fileOutput name)
    // 2=email
    // 3=nombre
    //*/

    stringstream fileOutput;
    stringstream urlOutput;
    stringstream urlTemp;

    stringstream email;
    stringstream nombre;
    //stringstream urlPatron;
    //fileOutput=std::string(argv[1]);

    // preparar N wavs
    int numPistas=2; // ballantines + voz

    // componer nombre de archivo
    fileOutput << string(argv[1]); // voz hace de nombre salida
    cout << fileOutput.str() << endl;

    email << string(argv[2]);   // arg 2=email
    for (int i=3;i<argc;i++) nombre << string(argv[i]) << " ";  // arg 3>...=nombre (por si lleva espacios)

    // componer rutas de temp y output
    urlOutput << PATH_OUTPUT << fileOutput.str() << ".mp3";
    urlTemp << PATH_TEMP << fileOutput.str() << ".wav";

    // preparar patron
    //urlPatron << "patrones/patron" << string(argv[1]) << ".txt";
    //Patron patron;
    //cout << "cargando patron: " << patron.load(urlPatron.str()) << endl;

    /*
    // comprobar si ya existe el archivo
    FILE *exists = fopen(urlOutput.str().c_str(),"r");
    if (exists!=NULL) {
        // el archivo ya existe
        // devolver su enlace, y terminar
        cout << "YA EXISTIA" << endl;
        cout << endl << endl << urlOutput.str() << endl;
        return 0;
    }
    //*/


    Wav *pistas=new Wav[numPistas];
    unsigned long *pos=new unsigned long[numPistas];
    unsigned long samplesSalida=0;

    pistas[0].load("pistas/ballantines.wav");
    pos[0]=0; // al comienzo;
    samplesSalida=pistas[0].numSamples; // pista ballantines marca longitud del resultado

    pistas[1].load(urlTemp.str());
    pos[1]=0; // al comienzo;


    /*
    // cargar los wavs de entrada
    for (int i=0;i<numPistas;i++) {
        stringstream name;
        if (i==0) { // primera pista es la voz enviada (argv 2)
            //name << "temp/B_" << string(argv[2]) << ".wav";   // 0=cmd 1=patron
            name << urlTemp.str();
        } else {    // resto son pistas almacenadas (argv 3..) (con orden contando desde 0...)
            name << "pistas/pista" << (i-1) << "_" << string(argv[i+2]) << ".wav";
        }
        cout << name.str() << endl;
        pistas[i].load(name.str());
        //pistas[i].trace();
        pos[i]=0; // lectura al inicio de su buffer

        // buscar longitud mayor, para preparar buffer de salida
        if (pistas[i].numSamples>samplesSalida) samplesSalida=pistas[i].numSamples;
    }
    //cout << "longitud salida: " << samplesSalida << endl;
    //*/

    // prepara espacio de salida (samplesSalida)
    Wav salida;
    salida.clear(samplesSalida);


    cout << "mezclar audio" << endl;
    // mezclar audio
    long temp1,temp2;
    short output;
    unsigned long tpos;
    for (unsigned long i=0;i<samplesSalida;i++) { // num samples
        temp1=0;
        temp2=0;
        for (int j=0;j<numPistas;j++) {
            tpos=pos[j];
            //if (j==0 && patron.checkNextMoment(i)) tpos=0; // reset SOLO "pista de voz" (para volverla a incorporar)
            if (tpos<pistas[j].numSamples*pistas[j].header->numChannels) {
                temp1=temp1+pistas[j].data[tpos];
                if ((pistas[j].header->numChannels)>1) tpos++;
                temp2=temp2+pistas[j].data[tpos];
                tpos++;
            }
            pos[j]=tpos;
            // saturacion (+ o -)
            if (temp1>SHRT_MAX) temp1=SHRT_MAX;
            else if (temp1<SHRT_MIN) temp1=SHRT_MIN;
            output=(short)temp1;
            salida.data[i*2]=output;    // x2 stereo

            if (temp2>SHRT_MAX) temp2=SHRT_MAX;
            else if (temp2<SHRT_MIN) temp2=SHRT_MIN;
            output=(short)temp2;
            salida.data[(i*2)+1]=output;    // x2 stereo +1 (segundo canal)
        }
    }

    //salida.save("salida.wav");
    cout << "save audio" << endl;
    salida.save(urlTemp.str());
    salida.close();
    cout << "tras guardar" << endl;

    // vaciar la memoria
    delete pistas;
    delete pos;

    stringstream cmd;
    cmd << "ffmpeg -y -i " << urlTemp.str() << " -metadata title=\"" << email.str() << "\" -metadata album=\"" << nombre.str() << "\" " << urlOutput.str();
    system(cmd.str().c_str());
    //system("ffmpeg -y -i salida.wav salida.mp3");
    //system("calc.exe");
    //popen("calc.exe","r");

    // eliminar archivo temporal
    //remove(urlTemp.str().c_str());

    cout << endl << endl << fileOutput.str() << endl;
    return 0;
}

//*/
