CXX = c++
COMPFLAGS = -O -g -Wall
INCLUDES = -I. -I../cgt
CFLAGS = $(COMPFLAGS) $(INCLUDES)

OBJS = integer.o itostr.o ibits.o itol.o
HDRS = integer.h uinteger.h
FILES = Makefile Makefile.be LibInteger.make integer.h uinteger.h \
	ibits.cc integer.cc itol.cc itostr.cc \
	test.cc test.std
LIB = libinteger.a
LIBS = ../cgt/libcgt.a
CGTDIR = /cgt
TARGET = $(CGTDIR)

all:	$(LIB) $(HDRS) test

export:	$(LIB) $(HDRS)
	cp -f $(HDRS) $(TARGET)/include
	cp -p -f $(LIB) $(TARGET)/lib

$(LIB):		$(OBJS)
	rm -f $(LIB)
	ar r $(LIB) $(OBJS)
	ranlib $(LIB)

test:	test.o $(LIB)
	$(CXX) $(CFLAGS) -o test test.o $(LIB) $(LIBS)
	./test >test.out 2>&1
	diff test.out test.std

integer.o:	integer.cc integer.h
ibits.o:	ibits.cc integer.h
itostr.o:	itostr.cc integer.h
itol.o:		itol.cc integer.h
test.o:		test.cc integer.h uinteger.h

clean:
	rm -f *.o *.a test

.SUFFIXES:	.cc .o

.cc.o:
	$(CXX) -c $(CFLAGS) $<

tar:
	tar -zcf integer.tgz $(FILES)
tarall:
	tar -zcf integer.tgz $(FILES) RCS

files:
	@echo $(FILES)
