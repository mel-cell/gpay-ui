FLUTTER ?= flutter
DEVICE ?=
GRADLE_OPTS ?= -Dorg.gradle.configuration-cache=false

.PHONY: help devices run reload restart analyze test clean

help:
	@printf '%s\n' 'make devices                 List connected Flutter devices' \
		'make run DEVICE=<device-id>  Run debug app with hot reload enabled' \
		'make reload                  Send hot reload to the active flutter run session' \
		'make restart                 Send hot restart to the active flutter run session' \
		'make analyze                 Analyze Dart code' \
		'make test                    Run Flutter tests' \
		'make clean                   Clean generated Flutter build output'

devices:
	$(FLUTTER) devices

run:
	@if [ -z "$(DEVICE)" ]; then \
		echo 'Pilih perangkat dengan make run DEVICE=<device-id>'; \
		exit 2; \
	fi
	GRADLE_OPTS='$(GRADLE_OPTS)' $(FLUTTER) run -d '$(DEVICE)'

reload:
	@echo 'Di terminal flutter run yang aktif, tekan r untuk hot reload.'

restart:
	@echo 'Di terminal flutter run yang aktif, tekan R untuk hot restart.'

analyze:
	$(FLUTTER) analyze

test:
	GRADLE_OPTS='$(GRADLE_OPTS)' $(FLUTTER) test

clean:
	$(FLUTTER) clean
