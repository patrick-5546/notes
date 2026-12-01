# Tasks for writing and checking the site; `make help` lists them.
# Each task runs through uv, which first creates or updates .venv from uv.lock.

# The tasks need GNU make 4 or newer: the shell settings below use its .SHELLFLAGS. An older one,
# such as macOS's own 3.81, would run them without failing on an error inside a pipeline.
ifneq ($(filter 0 1 2 3,$(firstword $(subst ., ,$(MAKE_VERSION)))),)
$(error The tasks need GNU make 4 or newer, not $(MAKE_VERSION); see README.md)
endif

# Recipes run with bash, which fails a recipe on its first failing command, including inside a
# pipeline. Flag undefined variables; no implicit rules, which a task runner never needs.
SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules
.SUFFIXES:

UV_RUN := uv run

.DEFAULT_GOAL := help
.PHONY: help serve build format lint links clean

# Python, which uv runs on every system, lists the tasks without updating .venv first.
help: ## List the tasks
	@$(UV_RUN) --quiet --no-project python -c "import re, sys; [print(f'  {name:<7} {text}') for path in sys.argv[1:] for name, text in re.findall(r'^([a-z-]+):.*## (.*)', open(path, encoding='utf-8').read(), re.M)]" $(MAKEFILE_LIST)

serve: ## Preview the site, with drafts, rebuilding it as pages change
	$(UV_RUN) zensical serve --open

build: ## Build the site into site/, as CI does; a broken link fails it
	$(UV_RUN) zensical build --clean

format: ## Fix what rumdl can in Markdown
	$(UV_RUN) rumdl fmt .

# actionlint also runs shellcheck on the workflows' scripts. zizmor audits the workflows' security,
# including the online audits when GH_TOKEN is set.
lint: ## Markdown, spelling and the GitHub workflows
	$(UV_RUN) rumdl check .
	$(UV_RUN) typos
	$(UV_RUN) actionlint
	$(UV_RUN) zizmor --quiet $(if $(filter undefined,$(origin GH_TOKEN)),--offline) .github

# lychee comes from the links dependency group, which only this task installs. The Links workflow
# runs it weekly, as other sites can change at any time.
links: ## Check the links to other sites
	$(UV_RUN) --group links lychee docs includes README.md AGENTS.md

clean: ## Remove the built site and the build caches
	rm -rf site .cache
