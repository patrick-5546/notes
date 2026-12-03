# Tasks for writing and checking the site; `make help` lists them.

# The tasks need GNU make 4 or newer: the shell settings below use its .SHELLFLAGS. An older one,
# such as macOS's own 3.81, would run them without failing on an error inside a pipeline.
ifneq ($(filter 0 1 2 3,$(firstword $(subst ., ,$(MAKE_VERSION)))),)
$(error The tasks need GNU make 4 or newer, not $(MAKE_VERSION); see README.md)
endif

SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules
.SUFFIXES:

UV_RUN := uv run

.DEFAULT_GOAL := help
.PHONY: help serve build format lint links clean

help: ## List the tasks
	@$(UV_RUN) --quiet --no-project python -c "import re, sys; [print(f'  {name:<7} {text}') for path in sys.argv[1:] for name, text in re.findall(r'^([a-z-]+):.*## (.*)', open(path, encoding='utf-8').read(), re.M)]" $(MAKEFILE_LIST)

serve: ## Preview the site, with drafts, rebuilding it as pages change
	$(UV_RUN) zensical serve --open

build: ## Build the site into site/; a broken link fails it
	$(UV_RUN) zensical build --clean

format: ## Fix what rumdl can in Markdown
	$(UV_RUN) rumdl fmt .

# actionlint also runs shellcheck on the workflows' scripts. zizmor's online audits need GH_TOKEN.
lint: ## Markdown, spelling and the GitHub workflows
	$(UV_RUN) rumdl check .
	$(UV_RUN) typos
	$(UV_RUN) actionlint
	$(UV_RUN) zizmor --quiet $(if $(filter undefined,$(origin GH_TOKEN)),--offline) .github

# lychee is large, so it has its own dependency group. This task installs that group alone, so a
# download that only the other tools need can't fail it.
links: ## Check the links to other sites
	$(UV_RUN) --only-group links lychee .

clean: ## Remove the built site and the caches
	rm -rf site .cache .lycheecache
