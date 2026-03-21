.PHONY: update-colonsh

## Update the colonsh formula. Usage: make update-colonsh VERSION=v0.0.5
update-colonsh:
	./update-colonsh.sh $(VERSION)
