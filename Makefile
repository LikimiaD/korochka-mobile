FLUTTER ?= flutter
DART ?= dart
DEVICE ?= chrome
ENV_FILE ?= .env.test
DEFINES = --dart-define-from-file=$(ENV_FILE)

.PHONY: get run test check format build-web build-apk clean

get:
	$(FLUTTER) pub get

run:
	$(FLUTTER) run -d $(DEVICE) $(DEFINES)

test:
	$(FLUTTER) test $(DEFINES)

check:
	$(DART) format --output=none --set-exit-if-changed lib test
	$(FLUTTER) analyze
	$(FLUTTER) test $(DEFINES)

format:
	$(DART) format lib test

build-web:
	$(FLUTTER) build web --release --dart-define=REGISTRATION=false $(DEFINES)

build-apk:
	$(FLUTTER) build apk --release $(DEFINES)

clean:
	$(FLUTTER) clean
