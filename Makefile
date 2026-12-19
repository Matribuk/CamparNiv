# Commandes de CamparNiv. `make help` liste les cibles.
# Les simulateurs sont désignés par leur nom et surchargeables :
#   make test IPHONE_SIM='iPhone Air'

IPHONE_SIM ?= iPhone 18 Pro Max
IPAD_SIM   ?= iPad Pro 13-inch (M5)
DERIVED    ?= build/DerivedData

XCB = xcodebuild -project CamparNiv.xcodeproj -derivedDataPath $(DERIVED)
DEST_IPHONE = platform=iOS Simulator,name=$(IPHONE_SIM),OS=latest
DEST_IPAD   = platform=iOS Simulator,name=$(IPAD_SIM),OS=latest

.DEFAULT_GOAL := help
.PHONY: help setup build test uitest screenshots site

help: ## Liste les commandes
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-12s %s\n", $$1, $$2}'

setup: ## Installe les outils, génère le projet, active les hooks
	@command -v xcodegen >/dev/null || brew install xcodegen
	@command -v gitleaks >/dev/null || brew install gitleaks
	xcodegen generate
	bundle install
	git config core.hooksPath .githooks

build: ## Compile l'app pour un simulateur iPhone
	$(XCB) -scheme CamparNiv -destination '$(DEST_IPHONE)' build

test: ## Tests unitaires et d'intégration (rapides)
	$(XCB) -scheme CamparNivUnitTests -destination '$(DEST_IPHONE)' test

uitest: ## Tests d'interface sur un iPhone puis un iPad
	$(XCB) -scheme CamparNiv -destination '$(DEST_IPHONE)' -only-testing:CamparNivUITests test
	$(XCB) -scheme CamparNiv -destination '$(DEST_IPAD)' -only-testing:CamparNivUITests test

screenshots: ## Captures d'écran (lane fastlane) puis copies README
	bundle exec fastlane screenshots
	# LOT 5 : compléter scripts/copier-captures-readme.sh (copies vers screenshots/).
	@if [ -x scripts/copier-captures-readme.sh ]; then scripts/copier-captures-readme.sh; \
	else echo "Copies README : à compléter par le lot 5."; fi

site: ## Sert docs/ sur http://localhost:8000
	python3 -m http.server 8000 --directory docs
