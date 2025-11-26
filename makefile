GBASEDBTDIR=/opt/gbase

DMI_INCL=$(GBASEDBTDIR)/incl/dmi
PUBLIC_INCL=$(GBASEDBTDIR)/incl/public
ESQL_INCL=$(GBASEDBTDIR)/incl/esql
IDS_INCL=$(GBASEDBTDIR)/incl

LIB_UDR_NAME=libudr4gbase8s.udr
DIST_DIR=.
DIST_UDR=${DIST_DIR}/${LIB_UDR_NAME}

CFLAGS=-O3 -ansi -std=c99 -fsigned-char
DFLAGS=-DLINUX -D_GNU_SOURCE -D_REENTRANT -Wall \
		-Wdeclaration-after-statement -DDISTRIB
PICFLAGS=-fPIC

LIB_UDR_SOURCE=udr_for_gbase8s.c
LIB_UDR_OBJECT=udr_for_gbase8s.o

all: $(LIB_UDR_SOURCE)
	gcc  $(CFLAGS) $(DFLAGS) -c $(PICFLAGS) $(LIB_UDR_SOURCE) \
		-I. -I${IDS_INCL} -I$(DMI_INCL) -I$(PUBLIC_INCL) \
		-DENABLED_UDR_CACHE -DMI_SERVBUILD -UNT_SERVER;
	gcc -shared -o $(LIB_UDR_NAME) $(LIB_UDR_OBJECT) -lm;

clean:
	rm *.o;
	rm *.udr;

