cc-fcode, a C to Fcode compiler for Open Firmware (IEEE 1275)
=============================================================

bin/cc-fcode    compiles C to Forth source; see README-Fcode for the options
                and for what it does not support
bin/of          SmartFirmware's host version: tokenizes, detokenizes and
                runs Fcode
examples/       sample drivers in C, the Forth (.4th) and Fcode (.fc)
                generated from them, and a Makefile to rebuild those

    fcdisp      display driver
    if_wx       Intel 82542/82543 ethernet driver
    if_em       Intel 8254x ethernet driver
    ps2kbd.c    PS/2 keyboard driver, to be included in another driver
    test-fcode  test program in Forth; test-fcode.run is its output

To compile, tokenize and detokenize a driver:

    cd examples
    ../bin/cc-fcode -g -DSTANDALONE fcdisp.c > fcdisp.4th
    ../bin/of -t fcdisp.4th fcdisp.fc < /dev/null
    ../bin/of -d fcdisp.fc < /dev/null

"../bin/of -f file" runs Forth or Fcode.  Without "< /dev/null", "of" reads
commands from the terminal once it is done.  To compile your own drivers,
include fcode.h, and fcpci.h for PCI devices.
