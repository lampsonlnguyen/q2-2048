Q2_CC ?= clang
Q2_LD ?= ld.lld
CFLAGS ?= -O2 -Wall -Wextra -Werror
Q2_CFLAGS ?= -Oz -Wall -Wextra -Werror
Q2_FLAGS = --target=mipsel-linux-gnu -march=mips32r2 -mabi=32 -mfp64 -mnan=2008 -mabs=2008 \
	-mno-abicalls -fno-pic -G0 -ffreestanding -fno-builtin -fno-stack-protector \
	-fno-unwind-tables -fno-asynchronous-unwind-tables
SOURCES = src/game.c src/input.c src/screen.c src/q2_lang.c
OBJECTS = $(patsubst src/%.c,build/%.o,$(SOURCES) src/platform_q2.c)
CARD = dist/.2048
LANGS = $(wildcard lang/*.q2l)

all: dist/q2-2048.zip

build/%.o: src/%.c src/game.h src/screen.h src/font.h src/q2_lang.h
	mkdir -p $(@D)
	$(Q2_CC) $(Q2_FLAGS) $(Q2_CFLAGS) -std=c11 -c $< -o $@

$(CARD)/q2-2048: $(OBJECTS)
	mkdir -p $(@D)
	$(Q2_LD) -m elf32ltsmip -static -e __start -s -z noexecstack -o $@ $^

$(CARD)/q2app: q2app Makefile
	mkdir -p $(@D)
	tr -d '\r' < $< > $@

$(CARD)/LICENSE.txt: LICENSE.txt
	mkdir -p $(@D)
	cp $< $@

$(CARD)/%.png: %.png
	mkdir -p $(@D)
	cp $< $@

$(CARD)/lang/%.q2l: lang/%.q2l
	mkdir -p $(@D)
	cp $< $@

dist/q2-2048.zip: $(CARD)/q2-2048 $(CARD)/q2app $(CARD)/LICENSE.txt $(CARD)/icon.png $(CARD)/icon-40.png $(CARD)/pane.png $(addprefix $(CARD)/,$(LANGS))
	cd dist && rm -f q2-2048.zip && zip -q q2-2048.zip $(patsubst dist/%,%,$^)

build/check: tests/check.c $(SOURCES) src/game.h src/screen.h src/font.h src/q2_lang.h
	mkdir -p $(@D)
	$(CC) $(CFLAGS) -std=c11 -Isrc -o $@ tests/check.c $(SOURCES)

build/lang-check: tests/lang_check.c src/q2_lang.c src/q2_lang.h
	mkdir -p $(@D)
	$(CC) -O1 -g -Wall -Wextra -Werror -fsanitize=address,undefined -std=c11 -Isrc -o $@ $(filter %.c,$^)

check: build/check build/lang-check
	./build/check
	python3 tools/langpack.py check
	./build/lang-check lang build

clean:
	rm -rf build dist

.PHONY: all check clean
