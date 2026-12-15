
.PHONY: pc n64 clean run-pc run-n64
pc:		; $(MAKE) -f mk/pc.mk
n64:	; $(MAKE) -f mk/n64.mk
clean_pc:	; $(MAKE) -f mk/pc.mk clean
clean_n64:	; $(MAKE) -f mk/n64.mk clean
