#ifndef PATRON_H_INCLUDED
#define PATRON_H_INCLUDED

#include <string>

class Patron {
    public:
        Patron();
        ~Patron();

        bool load(std::string url);
        unsigned long *moments;
        unsigned long maxIndex;
        unsigned long currentIndex;
        bool checkNextMoment(unsigned long current);
};


#endif // PATRON_H_INCLUDED
