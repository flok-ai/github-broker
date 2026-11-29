SHELL := /bin/bash
.DEFAULT_GOAL := update-repos-config
.PHONY: deploy update-repos-config

# Apply the broker manifests and restart the pods to pull the current latest image.
deploy:
	@set -e -o pipefail; \
	set -a; \
	source manifests/.env; \
	set +a; \
	: "$${AZURE_ACR_NAME:?Set AZURE_ACR_NAME in manifests/.env}"; \
	: "$${GH_APP_ID:?Set GH_APP_ID in manifests/.env}"; \
	echo "Deploying to cluster context: $$(kubectl config current-context)"; \
	kubectl -n github-broker create configmap github-broker-repos \
		--from-file=repos.flok.yaml --dry-run=client -o yaml | kubectl apply -f -; \
	envsubst '$$AZURE_ACR_NAME $$GH_APP_ID' < manifests/deployment.yaml | kubectl apply -f -; \
	kubectl apply -f manifests/service.yaml; \
	kubectl -n github-broker rollout restart deployment/github-broker; \
	kubectl -n github-broker rollout status deployment/github-broker --timeout=180s

# Use deploy after changing the Deployment or Service manifest.
update-repos-config:
	@set -e -o pipefail; \
	set -a; \
	source manifests/.env; \
	set +a; \
	kubectl -n github-broker create configmap github-broker-repos \
		--from-file=repos.flok.yaml --dry-run=client -o yaml | kubectl apply -f -; \
	kubectl -n github-broker rollout restart deployment/github-broker; \
	kubectl -n github-broker rollout status deployment/github-broker --timeout=180s
