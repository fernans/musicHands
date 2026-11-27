#ifndef __WAV_H__
#define __WAV_H__

#include <string>

class Wav {

    public:
        Wav();
        ~Wav();

        bool load(std::string url);
        bool close();

        bool clear(unsigned int length);
        bool save(std::string url);

        void trace(void);

        short* data;
        unsigned long numSamples;
        unsigned long pos;

        struct struct_header {
            char chunkID[4];
            unsigned long chunkSize;
            char format[4];

            char subChunk1ID[4];
            unsigned long subChunk1Size;
            unsigned short audioFormat;
            unsigned short numChannels;
            unsigned long sampleRate;
            unsigned long byteRate;
            unsigned short blockAlign;
            unsigned short bitsPerSample;

            char subChunk2ID[4];
            unsigned long subChunk2Size;
        } *header;
};

#endif // __WAV_H__
