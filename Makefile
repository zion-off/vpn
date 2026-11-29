PREFIX ?= /usr/local
BINDIR = $(DESTDIR)$(PREFIX)/bin
MANDIR = $(DESTDIR)$(PREFIX)/share/man/man1

.PHONY: install uninstall lint

install:
	install -d $(BINDIR) $(MANDIR)
	install -m 755 bin/vpn $(BINDIR)/vpn
	install -m 644 share/man/man1/vpn.1 $(MANDIR)/vpn.1

uninstall:
	rm -f $(BINDIR)/vpn $(MANDIR)/vpn.1

lint:
	shellcheck -s bash bin/vpn
	mandoc -T lint -W warning share/man/man1/vpn.1
