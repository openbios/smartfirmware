CXX = c++
CGTDIR = /cgt

.SUFFIXES:	.cc .o

.cc.o:
	$(CXX) $(CFLAGS) -c $<

all:	ccgen

ccgen:	ccgen.o
	$(CXX) $(CFLAGS) -o ccgen ccgen.o

export:	ccgen
	cp ccgen $(CGTDIR)/bin

clean:
	rm -f *.o ccgen
