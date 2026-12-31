# Compile the sample Fcode drivers with cc-fcode, and tokenize them with
# SmartFirmware's host version.
# "make" builds all; "make clean" also removes the prebuilt .4th and .fc
# files that came with the package.

CCFCODE = ../bin/cc-fcode
OF = ../bin/of

# -g keeps the names of all words in the Fcode, for debugging
CCFLAGS = -g

all: fcdisp.fc if_wx.fc if_em.fc test-fcode.fc

# display driver
fcdisp.4th: fcdisp.c fcode.h fcpci.h
	$(CCFCODE) $(CCFLAGS) -DSTANDALONE fcdisp.c > $@ || (rm -f $@; exit 1)

# Intel 82542/82543 ethernet driver: set the PCI IDs of your board here
if_wx.4th: if_wx.c fcode.h fcpci.h
	$(CCFCODE) $(CCFLAGS) -DVENDOR_ID=\"8086\" -DDEVICE_ID=\"1004\" \
		-DSUBSYSTEM_ID=\"0\" -DSUBSYSTEM_VENDOR_ID=\"0\" \
		if_wx.c > $@ || (rm -f $@; exit 1)

# Intel 8254x ethernet driver
if_em.4th: if_em.c fcode.h fcpci.h eeprom.h
	$(CCFCODE) $(CCFLAGS) if_em.c > $@ || (rm -f $@; exit 1)

# this one is written in Forth
test-fcode.fc: test-fcode
	$(OF) -t test-fcode $@ < /dev/null

.SUFFIXES: .4th .fc
.4th.fc:
	$(OF) -t $< $@ < /dev/null

clean:
	rm -f *.4th *.fc
