#include "wav.h"

#include <stdio.h>

#include <iostream>
using namespace std;

Wav::Wav() {};
Wav::~Wav() {
    close();
};

bool Wav::load(std::string url)
{
    // abrir archivo (read binary)
    FILE *finput= fopen(url.c_str(), "rb");
    if (finput==NULL) return false;
    rewind(finput);

    // leer cabecera
    header = new struct_header;
    if (header==NULL) return false;
    fread(header, 1, sizeof(struct_header), finput);
    if (feof(finput) || ferror(finput)) return false;

    // leer data
    data=new short[header->subChunk2Size/2];
    if (data==NULL) return false;
    fread(data, header->subChunk2Size, 1, finput);
    if (feof(finput) || ferror(finput)) return false;

    // cerrar archivo
    fclose(finput);

    // calcular numero de samples
    numSamples=(header->subChunk2Size)/(header->blockAlign);

    pos=0;

    return true;
};

bool Wav::close()
{
    delete data;
    delete header;
    return true;
};

bool Wav::clear(unsigned int length)
{
    delete data;
    data = new short[length*2]; // pero multiplicar por 2 por ser stereo
    delete header;
    numSamples=length;
    return true;
};

bool Wav::save(std::string url)
{
    // crear nuevo header (en base a numSamples)
    header=new struct_header;

    header->chunkID[0]='R';
    header->chunkID[1]='I';
    header->chunkID[2]='F';
    header->chunkID[3]='F';
    header->chunkSize=0; // rellenar al final
    header->format[0]='W';
    header->format[1]='A';
    header->format[2]='V';
    header->format[3]='E';

    header->subChunk1ID[0]='f';
    header->subChunk1ID[1]='m';
    header->subChunk1ID[2]='t';
    header->subChunk1ID[3]=' ';
    header->subChunk1Size=16;
    header->audioFormat=1;
    header->numChannels=2;
    header->sampleRate=44100;
    header->byteRate=44100*2*2; // 44100Hz * 2bytes(16bit) *2canales (stereo)
    header->blockAlign=4; // 16 bit stereo
    header->bitsPerSample = 16;

    header->subChunk2ID[0]='d';
    header->subChunk2ID[1]='a';
    header->subChunk2ID[2]='t';
    header->subChunk2ID[3]='a';
    header->subChunk2Size=0;    // rellenar al final

    // actualizar valores de Size
    header->subChunk2Size=numSamples*4;     // 16 bit (2 bytes) * 2 canales (stereo)
    header->chunkSize=(header->subChunk2Size+8)+(header->subChunk1Size+8)+4;

    // GRABAR EN DISCO
    // abrir archivo (write binary)
    FILE *finput= fopen(url.c_str(), "wb");
    if (finput==NULL) return false;
    rewind(finput);

    // escribir cabecera
    fwrite(header, 1, sizeof(struct_header), finput);
    if (ferror(finput)) return false;

    // escirbir data
    if (data==NULL) return false;
    fwrite(data, 1, header->subChunk2Size, finput);
    if (ferror(finput)) return false;

    // cerrar archivo
    fflush(finput);
    fclose(finput);

    return true;
};

void Wav::trace(void) {
    if (header!=NULL) {
        cout << "chunkID[4]     :" << header->chunkID[0] << header->chunkID[1] << header->chunkID[2] << header->chunkID[3]<< endl;
        cout << "chunkSize      :" << header->chunkSize << endl;
        cout << "format[4]      :" << header->format[0] << header->format[1] << header->format[2] << header->format[3] << endl;

        cout << "subChunk1ID[4] :" << header->subChunk1ID[0] << header->subChunk1ID[1] << header->subChunk1ID[2] << header->subChunk1ID[3] << endl;
        cout << "subChunk1Size  :" << header->subChunk1Size << endl;
        cout << "audioFormat    :" << header->audioFormat << endl;
        cout << "numChannels    :" << header->numChannels << endl;
        cout << "sampleRate     :" << header->sampleRate << endl;
        cout << "byteRate       :" << header->byteRate << endl;
        cout << "blockAlign     :" << header->blockAlign << endl;
        cout << "bitsPerSample  :" << header->bitsPerSample << endl;

        cout << "subChunk2ID[4] :" << header->subChunk2ID[0] << header->subChunk2ID[1] << header->subChunk2ID[2] << header->subChunk2ID[3] << endl;
        cout << "subChunk2Size  :" << header->subChunk2Size << endl;

        cout << "numSamples     :" << numSamples << endl;
    }
}


