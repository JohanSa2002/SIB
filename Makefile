.PHONY: help install dev check build preview android clean

.DEFAULT_GOAL := help

FRONTEND_MANAGER ?= bun

help: ## Muestra esta ayuda
	@echo 'Uso: make [objetivo]'
	@echo ''
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Instala las dependencias
	cd frontend && $(FRONTEND_MANAGER) install

dev: ## Servidor de desarrollo (http://localhost:5173)
	cd frontend && $(FRONTEND_MANAGER) run dev

check: ## Revisa los tipos de TypeScript
	cd frontend && bunx vue-tsc --noEmit -p tsconfig.app.json

build: ## Compila para producción
	cd frontend && $(FRONTEND_MANAGER) run build

preview: ## Sirve la compilación de producción
	cd frontend && $(FRONTEND_MANAGER) run preview

android: build ## Compila y sincroniza la app Android
	cd frontend && bunx cap sync android

clean: ## Borra los artefactos de compilación
	cd frontend && rm -rf dist node_modules/.vite

# Nombres anteriores, por compatibilidad
install-frontend: install
dev-frontend: dev
build-frontend: build
