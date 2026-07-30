APP_NAME ?= Pathcopy

.PHONY: build install test clean

build:
	./scripts/build-app.sh --name "$(APP_NAME)"

install:
	./scripts/install.sh --name "$(APP_NAME)"

test:
	./tests/verify.sh

clean:
	rm -rf dist
