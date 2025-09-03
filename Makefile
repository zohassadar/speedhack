tetris_obj := tetris.o

SHA1SUM := sha1sum

CA65 := ca65
LD65 := ld65
nesChrEncode := python3 tools/nes-util/nes_chr_encode.py

tetris.nes: tetris.o

tetris:= tetris.nes

.SUFFIXES:
.SECONDEXPANSION:
.PRECIOUS:
.SECONDARY:
.PHONY: clean compare tools goofy tourney goofytourn
.PHONY: clean compare tools goofy


CAFLAGS = -g
LDFLAGS =

compare: $(tetris)
	$(SHA1SUM) -c tetris.sha1

clean:
	rm -f  $(tetris_obj) $(tetris) *.d *.lst *.dbg *.lbl gfx/*.chr
	$(MAKE) clean -C tools/cTools/

tools:
	$(MAKE) -C tools/cTools/

goofy: CAFLAGS += -D GOOFY
goofy: $(tetris)

tourney: CAFLAGS += -D TOURNAMENT
tourney: $(tetris)

goofytourn: CAFLAGS += -D TOURNAMENT -D GOOFY
goofytourn: $(tetris)

# Build tools when building the rom.
# This has to happen before the rules are processed, since that's when scan_includes is run.
ifeq (,$(filter clean tools/cTools/,$(MAKECMDGOALS)))
$(info $(shell $(MAKE) -C tools/cTools/))
endif


%.o: dep = $(shell tools/cTools/scan_includes $(@D)/$*.asm)
$(tetris_obj): %.o: %.asm $$(dep)
		$(CA65) $(CAFLAGS) -l $(basename $@).lst $*.asm -o $@

%: %.cfg
		$(LD65) $(LDFLAGS) -Ln $(basename $@).lbl --dbgfile $(basename $@).dbg -o $@ -C $< $(tetris_obj)
		python debugview.py $(basename $@).nes

%.bin: %.py
		python3 $?

%.chr: %.png
		$(nesChrEncode) $< $@
