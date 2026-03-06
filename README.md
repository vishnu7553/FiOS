# FiOS
**FRIDAY Integrated Operating System - An AI-Native Operating Environment**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Go Version](https://img.shields.io/badge/Go-1.22+-00ADD8)](https://golang.org/)
[![Python Version](https://img.shields.io/badge/Python-3.8+-3776AB)](https://python.org/)

---

## Table of Contents

- [Introduction](#introduction)
- [Project Status](#project-status)
- [What is FiOS?](#what-is-fios)
- [What is FRIDAY?](#what-is-friday)
- [Design Goals](#design-goals)
- [The FRIDAY Runtime](#the-friday-runtime-ai–system-integration-layer)
- [The Three Components](#the-three-components)
- [How Everything Works Together](#how-everything-works-together)
- [Repository Structure](#repository-structure)
- [The Big Picture](#the-big-picture)
- [Quick Start](#quick-start)
- [License](#license)

## Introduction

FiOS (FRIDAY Integrated Operating System) is an experimental AI-native operating environment designed to integrate artificial intelligence directly into the way users interact with their system.

In traditional operating systems, users must translate their intentions into commands, scripts, or graphical actions. FiOS explores a different approach: **users communicate intent to an AI system** that understands the request, determines the necessary system operations, and executes them safely.

Rather than building an entirely new kernel from scratch, FiOS builds upon existing mature foundations. In practice, FiOS builds on top of existing Linux systems, using the Linux kernel and standard system tools as the foundation while introducing an AI-driven interaction layer. This allows the project to focus on what makes it unique: the AI-native interface layer that transforms how users interact with their computer.

At the center of this interaction model is **FRIDAY**, a custom language model designed to act as the primary interface between the user and the operating environment.

FRIDAY allows users to perform tasks ranging from simple file operations to complex system workflows using natural language, while the underlying runtime infrastructure translates those requests into controlled system actions.

This repository contains the **FRIDAY Runtime (AI–System Integration Layer)** — the set of components responsible for enabling the FRIDAY model to interact safely with the system.


## System Architecture

<p align="center">
  <img src="docs\FiOS Architecture.png" alt="FiOS System Architecture" width="700">
</p>


## Project Status

FiOS is currently in an early development stage.

The components in this repository represent the FRIDAY Runtime — the infrastructure that enables the FRIDAY language model to interact with an operating system.

At present, the runtime operates on existing Linux-based systems. Future development will progressively integrate these components into a more tightly coupled operating environment.


## What is FiOS?

FiOS is an **AI-native operating environment** where artificial intelligence becomes the primary interface for system interaction.

It is not simply an AI application layer. Instead, FiOS represents an operating environment where artificial intelligence becomes the primary interface for interacting with system capabilities.


The operating system foundation provides the stable base, while the FiOS runtime introduces intelligent orchestration and natural language interaction capabilities.

In its long-term vision, FiOS may evolve into a **dedicated system environment** where AI is deeply integrated into every aspect of the user experience.

## What is FRIDAY?

FRIDAY is the **language model that serves as the AI interface** of FiOS, allowing users to control the system using natural language.

Its role is to interpret user intent expressed in natural language and translate it into structured actions that can be executed safely.

FRIDAY is responsible for:

- interpreting user intent from natural language
- reasoning about system state and available tools
- generating structured commands or actions
- analyzing command output and errors
- returning clear responses to the user

FRIDAY does not interact directly with the operating system. All system operations are mediated through the FRIDAY Runtime, which ensures that commands are executed in controlled environments.

The model is designed to run **entirely locally**, allowing the system to operate without cloud dependencies.


## Design Goals

FiOS and the FRIDAY runtime are designed around several core principles.

### Local-First Operation

The system runs entirely on the user's machine. No external services or cloud APIs are required for normal operation.

This ensures:
- full user privacy
- predictable performance
- independence from external infrastructure
- no telemetry or data collection
- complete control over your own system


### Lightweight System Integration

FiOS is designed to remain lightweight and efficient.

Instead of introducing heavy system overhead, the runtime components are designed to integrate with existing system tools and workflows while minimizing additional resource consumption.

Key design choices include:
- lightweight orchestration services written in Go
- local model inference using efficient backends
- modular architecture that allows components to run independently
- reliance on existing system infrastructure rather than replacing it


### Minimal Resource Utilization

The system is built with careful attention to resource usage.

FRIDAY and its supporting runtime components are designed to operate with minimal CPU, memory, and system overhead while still providing meaningful AI-assisted system interaction.

Quantized local models and efficient inference engines allow the system to run on **typical personal computers without requiring specialized hardware**.


### Fully Local Intelligence

FRIDAY operates entirely locally on the user's system.

This means:
- no telemetry
- no remote inference
- no external dependency for core functionality
- complete privacy for all user interactions

All reasoning, command generation, and system interaction occur within the local machine.


## The FRIDAY Runtime (AI–System Integration Layer)

The components in this repository form the **FRIDAY Runtime**, the infrastructure that enables the FRIDAY model to interact safely with the operating system.

These components act as the execution and coordination layer that **mediates all interaction** between the AI model and the operating system.

```
User
  ↓
UI (Human Interaction Layer)
  ↓
Orchestrator (Control and Coordination)
  ↓
Engine (runs FRIDAY model)
  ↓
Command Execution Environment
  ↓
Operating System
```

The runtime ensures that all system interactions remain transparent, controlled, and observable by the user.

## The Three Components

### FRIDAY UI

[![Repo](https://img.shields.io/badge/GitHub-Friday--UI-181717?logo=github)](https://github.com/vishnu7553/Friday-UI)

The UI is the **human interaction layer** of the system.

It provides the interface through which users communicate with FRIDAY and observe the results of system operations. The UI does not execute any commands directly — it simply relays user input to the orchestrator and displays responses.

**What it does:**
- Provides a chat interface for natural language interaction
- Displays FRIDAY's responses in formatted message bubbles
- Shows live command execution output
- Offers controls for starting and stopping the runtime

**What it does NOT do:**
- Execute system commands
- Interface directly with the language model
- Make decisions about system operations

The UI is built with Python and GTK3, creating a floating chat window that stays accessible while you work.


### FRIDAY Orchestrator

[![Repo](https://img.shields.io/badge/GitHub-Friday--Orchestrator-181717?logo=github)](https://github.com/vishnu7553/Friday-Orchestrator)

The Orchestrator is the **control and coordination layer** of the system.

It acts as the central nervous system, managing all communication between components and ensuring that operations execute safely. The orchestrator is the only component that directly interfaces with both the user interface and the operating system.

**What it does:**
- Receives user messages from the UI via Unix socket
- Maintains conversation context and history
- Sends formatted prompts to FRIDAY through the Engine
- Parses structured responses from the model
- Executes approved commands in isolated environments
- Captures command output and sends it back for analysis
- Manages the lifecycle of the model server

**What it does NOT do:**
- Run the language model itself
- Make autonomous decisions without model input
- Expose the system directly to untrusted input

The orchestrator is written in Go for performance and concurrency.


### FRIDAY Engine

[![Repo](https://img.shields.io/badge/GitHub-Friday--Engine-181717?logo=github)](https://github.com/vishnu7553/Friday-Engine)

The Engine is the **model execution layer** of the system.

It is responsible for running the FRIDAY language model and providing an interface for the orchestrator to send prompts and receive responses. The engine abstracts away the complexity of model loading, hardware acceleration, and inference.

**What it does:**
- Loads the FRIDAY GGUF model file into memory
- Manages hardware resources (CPU/GPU) for inference
- Provides an inference API used by the orchestrator
- Handles model server lifecycle (start, stop, restart)
- Returns structured responses from the model

**What it does NOT do:**
- Interpret or act on model responses
- Execute system commands
- Interface directly with the user

The engine uses efficient inference backends to run models locally.


### FRIDAY Model

[![HF](https://img.shields.io/badge/Hugging%20Face-FRIDAY-FFD21E)](https://huggingface.co/Vishnu7553/FRIDAY)

The FRIDAY model is the **intelligence layer** — the actual language model that understands user intent and generates actions.

The model is a custom fine-tuned LLM optimized for system interaction tasks. It receives prompts containing conversation history and system state, and returns structured responses that include thinking, user-facing messages, and actions to execute.

The model weights are hosted separately due to their size.


## How Everything Works Together

<p align="center">
  <img src="docs/Flow.png" alt="FRIDAY Runtime Execution Flow" width="500">
</p>

### The Complete Flow

```
1. User types a message in the UI chat interface
         ↓
2. UI sends the message to the Orchestrator
         ↓
3. Orchestrator builds context from conversation history
         ↓
4. Orchestrator sends the prompt to FRIDAY through the Engine
         ↓
5. Engine runs the model and returns a structured response
         ↓
6. Orchestrator parses the response into:
   • [THINKING] - Model's internal reasoning
   • [USER] - Message to display to user
   • [ACTIONS] - Commands to execute (if any)
         ↓
7. If actions exist, Orchestrator:
   • Creates isolated execution environment
   • Executes each command in sequence
   • Captures all output
         ↓
8. Command output is sent back through the Engine for analysis
         ↓
9. Orchestrator sends results back to UI
         ↓
10. UI displays both the conversation and execution output
```

### Safety and Control

The architecture is designed with multiple safety layers:

- **Isolation**: All commands execute in isolated environments, separate from the main system
- **Transparency**: Users can see exactly what is being executed
- **Mediation**: The model never interacts directly with the system — all operations pass through the orchestrator
- **User supervision**: No command executes without the user being able to observe it in real-time


## Repository Structure

This is a **meta-repository** that contains the three component repositories as submodules:

```
FiOS/
│
├── ORCHESTRATOR/           # FRIDAY Orchestrator (Go)
│   └── (component files)
│
├── UI/                     # FRIDAY UI (Python/GTK)
│   └── (component files)
│
├── FRIDAY-Engine/           # FRIDAY Engine (inference + scripts)
│   └── (component files)
│
├── Makefile                 # Master build file
└── README.md                # This documentation
```

Each component repository is self-contained and can be used independently, but together they form the complete FRIDAY Runtime.

---

## The Big Picture

This project represents the **language model implementation layer** of the broader FiOS vision.

FiOS aims to create an **AI-native operating environment** where AI is not just an application you run, but the primary interface through which you interact with your computer. The components in this repository enable that vision by providing the infrastructure for a language model to safely understand, reason, and act within an existing system.

The relationship between components:

```
FiOS (AI-Native Operating Environment)
  │
  └── FRIDAY (Language Model - The Intelligence)
        │
        └── FRIDAY Runtime (AI–System Integration Layer)
              ├── UI - Human interaction layer
              ├── Orchestrator - Control and coordination
              └── Engine - Model execution layer
```

The runtime implemented here is the **foundation** — the essential infrastructure that allows FRIDAY to operate within a system environment.

---

## Quick Start

```bash
# Clone with all submodules
git clone --recurse-submodules https://github.com/vishnu7553/FiOS
cd FiOS

# Build all components
make all

# Download the FRIDAY model (you will be prompted)
make model

# Start the system
make run
```

For detailed setup instructions, refer to each component's individual repository.


## License

MIT License - see [LICENSE](LICENSE)

Component licenses:
- FRIDAY Orchestrator: MIT
- FRIDAY UI: MIT
- FRIDAY Engine (scripts): MIT
- Inference backend: MIT (from upstream projects)
- FRIDAY Model: See [Hugging Face repository](https://huggingface.co/Vishnu7553/FRIDAY)


## Author

**Vishnu Vardhan**
- GitHub: [@vishnu7553](https://github.com/vishnu7553)
- Project: [github.com/vishnu7553/FiOS](https://github.com/vishnu7553/FiOS)


*FiOS is an AI-native operating environment. FRIDAY is the AI interface that allows users to control the system using natural language. The project focuses on local-first operation, lightweight integration, and minimal resource usage. All components run locally on existing operating systems, ensuring privacy, control, and minimal system overhead.*