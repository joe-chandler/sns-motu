obj-m := snd-motu.o

ccflags-y += -Wall
# ccflags-y += -DCONFIG_SND_DEBUG

KDIR := /lib/modules/$(shell uname -r)/build
PWD  := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean

