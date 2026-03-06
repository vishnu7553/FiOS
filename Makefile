# FiOS - FRIDAY Orchestration System
# Master Makefile for the entire ecosystem

.PHONY: help setup verify orchestrator ui engine model all all-with-model install uninstall run stop status clean distclean info

SHELL := /bin/bash
INSTALL_DIR ?= $(HOME)/.FiOS
BIN_DIR ?= $(HOME)/bin
LOCAL_BIN_DIR := $(HOME)/.local/bin
LOG_DIR := $(INSTALL_DIR)/logs
MEMORY_DIR := $(INSTALL_DIR)/memory
MODEL_DIR := $(INSTALL_DIR)/models
CONFIG_DIR := $(INSTALL_DIR)/config

# GitHub repo names (for cloning)
ORCHESTRATOR_REPO := Friday-Orchestrator
UI_REPO := Friday-UI
ENGINE_REPO := Friday-Engine

# Local directory names (clean and simple)
ORCHESTRATOR_DIR := ORCHESTRATOR
UI_DIR := UI
ENGINE_DIR := FRIDAY-Engine

# Detect available bin directory
ifeq ($(wildcard $(BIN_DIR)),)
    ifeq ($(wildcard $(LOCAL_BIN_DIR)),)
        TARGET_BIN := $(HOME)/bin
        $(shell mkdir -p $(TARGET_BIN))
    else
        TARGET_BIN := $(LOCAL_BIN_DIR)
    endif
else
    TARGET_BIN := $(BIN_DIR)
endif

help:
	@echo "FiOS - FRIDAY Orchestration System"
	@echo "=================================="
	@echo ""
	@echo "Available commands:"
	@echo "  make setup          - Clone all repositories and rename locally"
	@echo "  make verify         - Verify project structure and dependencies"
	@echo "  make orchestrator   - Build orchestrator (uses its own Makefile)"
	@echo "  make ui             - Setup UI (no build needed)"
	@echo "  make engine         - Setup engine scripts"
	@echo "  make model          - Download model from Hugging Face (prompts for confirmation)"
	@echo "  make all            - Build everything (except model)"
	@echo "  make all-with-model - Build everything including model download"
	@echo "  make install        - Install binaries to $(TARGET_BIN)"
	@echo "  make uninstall      - Remove installed binaries"
	@echo "  make run            - Start the complete system"
	@echo "  make stop           - Stop all services"
	@echo "  make status         - Check status of all components"
	@echo "  make clean          - Clean build artifacts"
	@echo "  make distclean      - Remove everything (including submodules and models)"
	@echo "  make info           - Show installation paths"

setup:
	@echo "Setting up FiOS repositories..."
	@echo ""
	@echo "Cloning orchestrator..."
	@if [ ! -d $(ORCHESTRATOR_DIR) ]; then \
		git clone https://github.com/vishnu7553/$(ORCHESTRATOR_REPO).git $(ORCHESTRATOR_DIR); \
	else \
		echo "  $(ORCHESTRATOR_DIR) already exists"; \
	fi
	@echo ""
	@echo "Cloning UI..."
	@if [ ! -d $(UI_DIR) ]; then \
		git clone https://github.com/vishnu7553/$(UI_REPO).git $(UI_DIR); \
	else \
		echo "  $(UI_DIR) already exists"; \
	fi
	@echo ""
	@echo "Cloning engine..."
	@if [ ! -d $(ENGINE_DIR) ]; then \
		git clone https://github.com/vishnu7553/$(ENGINE_REPO).git $(ENGINE_DIR); \
	else \
		echo "  $(ENGINE_DIR) already exists"; \
	fi
	@echo ""
	@mkdir -p $(INSTALL_DIR)/{bin,logs,memory,models,config}
	@echo "Setup complete"
	@echo ""
	@echo "Local structure:"
	@echo "  $(ORCHESTRATOR_DIR)/  - Orchestrator (Go backend)"
	@echo "  $(UI_DIR)/            - User interface (GTK)"
	@echo "  $(ENGINE_DIR)/        - Inference engine"

verify:
	@echo "Verifying FiOS project structure..."
	@echo ""
	@ERRORS=0; \
	\
	# Check directories exist \
	for dir in $(ORCHESTRATOR_DIR) $(UI_DIR) $(ENGINE_DIR); do \
		if [ ! -d "$$dir" ]; then \
			echo "ERROR: Missing $$dir directory (run 'make setup')"; \
			ERRORS=$$((ERRORS+1)); \
		else \
			echo "OK: Found $$dir"; \
		fi \
	done; \
	\
	# Check orchestrator files \
	if [ -d $(ORCHESTRATOR_DIR) ]; then \
		if [ ! -f $(ORCHESTRATOR_DIR)/Makefile ]; then \
			echo "WARNING: $(ORCHESTRATOR_DIR)/Makefile not found"; \
		else \
			echo "OK: $(ORCHESTRATOR_DIR)/Makefile present"; \
		fi; \
		if [ ! -f $(ORCHESTRATOR_DIR)/main.go ]; then \
			echo "ERROR: $(ORCHESTRATOR_DIR)/main.go not found"; \
			ERRORS=$$((ERRORS+1)); \
		else \
			echo "OK: $(ORCHESTRATOR_DIR)/main.go present"; \
		fi; \
	fi; \
	\
	# Check UI files \
	if [ -d $(UI_DIR) ]; then \
		if [ ! -f $(UI_DIR)/Friday.sh ]; then \
			echo "ERROR: $(UI_DIR)/Friday.sh not found"; \
			ERRORS=$$((ERRORS+1)); \
		else \
			echo "OK: $(UI_DIR)/Friday.sh present"; \
		fi; \
	fi; \
	\
	# Check engine files \
	if [ -d $(ENGINE_DIR) ]; then \
		if [ ! -f $(ENGINE_DIR)/friday-engine ]; then \
			echo "ERROR: $(ENGINE_DIR)/friday-engine not found"; \
			ERRORS=$$((ERRORS+1)); \
		else \
			echo "OK: $(ENGINE_DIR)/friday-engine present"; \
		fi; \
		if [ ! -f $(ENGINE_DIR)/inference/bin/llama-server ]; then \
			echo "WARNING: $(ENGINE_DIR)/inference/bin/llama-server not found"; \
		else \
			echo "OK: $(ENGINE_DIR)/inference/bin/llama-server present"; \
		fi; \
	fi; \
	\
	# Check dependencies \
	echo ""; \
	echo "Checking system dependencies:"; \
	command -v go >/dev/null 2>&1 && echo "OK: Go installed" || echo "WARNING: Go not found (needed for orchestrator)"; \
	command -v python3 >/dev/null 2>&1 && echo "OK: Python3 installed" || echo "WARNING: Python3 not found (needed for UI)"; \
	command -v tmux >/dev/null 2>&1 && echo "OK: tmux installed" || echo "WARNING: tmux not found (needed for command isolation)"; \
	command -v wget >/dev/null 2>&1 && echo "OK: wget installed" || echo "WARNING: wget not found (needed for model download)"; \
	command -v git >/dev/null 2>&1 && echo "OK: git installed" || echo "ERROR: git not found"; \
	\
	# Check directories \
	echo ""; \
	echo "Checking installation directories:"; \
	for dir in $(INSTALL_DIR) $(LOG_DIR) $(MEMORY_DIR) $(MODEL_DIR); do \
		if [ -d "$$dir" ]; then \
			echo "OK: $$dir exists"; \
		else \
			echo "INFO: $$dir missing (will be created during setup)"; \
		fi \
	done; \
	\
	# Check model \
	echo ""; \
	echo "Checking model:"; \
	if [ -f "$(MODEL_DIR)/friday.Q4_K_M.gguf" ] || [ -f "$(ENGINE_DIR)/FRIDAY/friday.Q4_K_M.gguf" ]; then \
		echo "OK: Model file present"; \
	else \
		echo "INFO: Model not found (run 'make model' to download)"; \
	fi; \
	\
	echo ""; \
	if [ $$ERRORS -eq 0 ]; then \
		echo "All critical components verified!"; \
	else \
		echo "Found $$ERRORS critical issues. Run 'make setup' first."; \
		exit 1; \
	fi

orchestrator:
	@echo "Building orchestrator (using its Makefile)..."
	@cd $(ORCHESTRATOR_DIR) && $(MAKE) all
	@echo "Orchestrator built"

ui:
	@echo "Setting up UI..."
	@cd $(UI_DIR) && chmod +x Friday.sh
	@echo "UI ready"

engine:
	@echo "Setting up engine..."
	@cd $(ENGINE_DIR) && chmod +x friday-engine
	@echo "Engine ready"

model:
	@echo "Model Download"
	@echo "--------------"
	@read -p "Download FRIDAY model from Hugging Face (~4GB)? [y/N] " -n 1 -r; \
	echo ""; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		echo "Downloading model..."; \
		mkdir -p $(MODEL_DIR); \
		wget -q --show-progress -O $(MODEL_DIR)/friday.Q4_K_M.gguf \
			https://huggingface.co/Vishnu7553/FRIDAY/resolve/main/friday.Q4_K_M.gguf; \
		echo "Model downloaded to $(MODEL_DIR)"; \
		echo ""; \
		echo "Creating symlink in $(ENGINE_DIR)/FRIDAY/..."; \
		mkdir -p $(ENGINE_DIR)/FRIDAY; \
		ln -sf $(MODEL_DIR)/friday.Q4_K_M.gguf $(ENGINE_DIR)/FRIDAY/; \
		echo "Symlink created"; \
	else \
		echo "Download skipped. You can download manually later from:"; \
		echo "   https://huggingface.co/Vishnu7553/FRIDAY"; \
	fi

all: setup verify orchestrator ui engine
	@echo ""
	@echo "FiOS components built successfully!"
	@echo ""
	@echo "Next steps:"
	@echo "  1. Install binaries:  make install"
	@echo "  2. Download model:     make model"
	@echo "  3. Start the system:   make run"
	@echo ""

all-with-model: setup verify orchestrator ui engine model
	@echo "FiOS fully built with model!"
	@echo ""
	@echo "Next step:"
	@echo "  Start the system:  make run"

install: orchestrator ui engine
	@echo "Installing binaries to $(TARGET_BIN)..."
	@mkdir -p $(TARGET_BIN)
	
	@# Install orchestrator
	@if [ -f $(ORCHESTRATOR_DIR)/orchestrator ]; then \
		cp $(ORCHESTRATOR_DIR)/orchestrator $(TARGET_BIN)/friday-orchestrator; \
		chmod +x $(TARGET_BIN)/friday-orchestrator; \
		echo "Installed friday-orchestrator"; \
	else \
		echo "WARNING: orchestrator binary not found, run 'make orchestrator' first"; \
	fi
	
	@# Install CLI client
	@if [ -f $(ORCHESTRATOR_DIR)/friday-cli ]; then \
		cp $(ORCHESTRATOR_DIR)/friday-cli $(TARGET_BIN)/friday-cli; \
		chmod +x $(TARGET_BIN)/friday-cli; \
		echo "Installed friday-cli"; \
	else \
		echo "WARNING: friday-cli not found, run 'make orchestrator' first"; \
	fi
	
	@# Install UI launcher
	@echo "#!/bin/bash" > $(TARGET_BIN)/friday-ui
	@echo "cd $(PWD)/$(UI_DIR) && ./Friday.sh" >> $(TARGET_BIN)/friday-ui
	@chmod +x $(TARGET_BIN)/friday-ui
	@echo "Installed friday-ui (launcher)"
	
	@# Install engine controller
	@if [ -f $(ENGINE_DIR)/friday-engine ]; then \
		cp $(ENGINE_DIR)/friday-engine $(TARGET_BIN)/friday-engine; \
		chmod +x $(TARGET_BIN)/friday-engine; \
		echo "Installed friday-engine"; \
	else \
		echo "WARNING: friday-engine not found, run 'make engine' first"; \
	fi
	
	@# Create config symlink
	@mkdir -p $(CONFIG_DIR)
	@if [ -f $(ORCHESTRATOR_DIR)/config.yaml ]; then \
		cp $(ORCHESTRATOR_DIR)/config.yaml $(CONFIG_DIR)/orchestrator.yaml.example; \
		echo "Config example copied to $(CONFIG_DIR)"; \
	fi
	
	@echo ""
	@echo "Installation complete!"
	@echo "Add $(TARGET_BIN) to your PATH if not already:"
	@echo "  export PATH=\$$PATH:$(TARGET_BIN)"
	@echo ""
	@echo "You can now run:"
	@echo "  friday-orchestrator --debug"
	@echo "  friday-ui"
	@echo "  friday-engine start"

uninstall:
	@echo "Removing installed binaries from $(TARGET_BIN)..."
	@rm -f $(TARGET_BIN)/friday-orchestrator 2>/dev/null || true
	@rm -f $(TARGET_BIN)/friday-cli 2>/dev/null || true
	@rm -f $(TARGET_BIN)/friday-ui 2>/dev/null || true
	@rm -f $(TARGET_BIN)/friday-engine 2>/dev/null || true
	@echo "Uninstall complete"

run:
	@echo "Starting FiOS..."
	@echo ""
	@# Check if model exists
	@if [ ! -f $(ENGINE_DIR)/FRIDAY/friday.Q4_K_M.gguf ] && [ ! -f $(MODEL_DIR)/friday.Q4_K_M.gguf ]; then \
		echo "ERROR: Model not found. Run 'make model' first."; \
		exit 1; \
	fi
	
	@echo "1. Starting engine..."
	@cd $(ENGINE_DIR) && ./friday-engine start &
	@sleep 3
	
	@echo "2. Starting orchestrator..."
	@cd $(ORCHESTRATOR_DIR) && $(MAKE) run-orchestrator &
	@sleep 2
	
	@echo "3. Launching UI..."
	@cd $(UI_DIR) && ./Friday.sh &
	
	@echo ""
	@echo "All components started. Press Esc in UI to quit, or run 'make stop'"

stop:
	@echo "Stopping FiOS services..."
	@-pkill -f "llama-server" 2>/dev/null || true
	@-pkill -f "orchestrator" 2>/dev/null || true
	@-cd $(ENGINE_DIR) && ./friday-engine stop 2>/dev/null || true
	@echo "All services stopped"

status:
	@echo "FiOS Component Status"
	@echo "====================="
	@echo ""
	@echo "Engine:"
	@-cd $(ENGINE_DIR) && ./friday-engine status 2>/dev/null || echo "   Not running"
	@echo ""
	@echo "Orchestrator:"
	@-ps aux | grep -v grep | grep orchestrator > /dev/null && echo "   Running" || echo "   Not running"
	@echo ""
	@echo "UI:"
	@-ps aux | grep -v grep | grep Friday.sh > /dev/null && echo "   Running" || echo "   Not running"
	@echo ""
	@echo "Model file:"
	@if [ -f "$(ENGINE_DIR)/FRIDAY/friday.Q4_K_M.gguf" ]; then \
		echo "   Model present in $(ENGINE_DIR)/FRIDAY/"; \
	elif [ -f "$(MODEL_DIR)/friday.Q4_K_M.gguf" ]; then \
		echo "   Model in $(MODEL_DIR) but not linked to $(ENGINE_DIR)/FRIDAY/"; \
		echo "   Run: ln -sf $(MODEL_DIR)/friday.Q4_K_M.gguf $(ENGINE_DIR)/FRIDAY/"; \
	else \
		echo "   Model not found (run 'make model')"; \
	fi

clean:
	@echo "Cleaning build artifacts..."
	@cd $(ORCHESTRATOR_DIR) && $(MAKE) clean 2>/dev/null || true
	@rm -rf $(LOG_DIR)/* 2>/dev/null || true
	@echo "Clean complete"

distclean: clean uninstall
	@echo "Full cleanup..."
	@-make stop 2>/dev/null || true
	@rm -rf $(INSTALL_DIR) 2>/dev/null || true
	@rm -rf $(ORCHESTRATOR_DIR) $(UI_DIR) $(ENGINE_DIR) 2>/dev/null || true
	@echo "Full cleanup complete"

info:
	@echo "FiOS Installation Info"
	@echo "======================"
	@echo "Meta repository:  $(PWD)"
	@echo "Install directory: $(INSTALL_DIR)"
	@echo "Binary directory:  $(TARGET_BIN)"
	@echo "Log directory:     $(LOG_DIR)"
	@echo "Model directory:   $(MODEL_DIR)"
	@echo "Config directory:  $(CONFIG_DIR)"
	@echo ""
	@echo "Component locations:"
	@echo "  Orchestrator:  $(PWD)/$(ORCHESTRATOR_DIR)"
	@echo "  UI:            $(PWD)/$(UI_DIR)"
	@echo "  Engine:        $(PWD)/$(ENGINE_DIR)"
	@echo ""
	@echo "Installed commands:"
	@echo "  friday-orchestrator - Start the orchestrator service"
	@echo "  friday-cli          - Command-line interface"
	@echo "  friday-ui           - Launch graphical interface"
	@echo "  friday-engine       - Control the model server"
	@echo ""
	@echo "PATH: Add this to your shellrc:"
	@echo "  export PATH=\$$PATH:$(TARGET_BIN)"