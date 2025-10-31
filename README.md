# n8n Local Development

A local development environment setup for **n8n** workflow automation platform integrated with **Ollama** for local LLM capabilities, including Snowflake MCP Server support.

## 📋 Overview

This project provides a Docker-based local development environment that combines:
- **n8n**: Open-source workflow automation platform
- **Ollama**: Local LLM inference engine
- **MCP Server for Snowflake**: Model Context Protocol server for Snowflake integration
- **Agent for Testing MCP**: MCP testing workflow

Perfect for developing and testing n8n workflows locally with AI/ML capabilities without relying on external APIs.

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Git
- macOS, Linux, or Windows (with Docker Desktop)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/n8n-local-development.git
   cd n8n-local-development
   ```

2. **Start the services**
   ```bash
   make start
   ```
   Or manually:
   ```bash
   docker compose up -d
   ```

3. **Access n8n**
   - Open your browser: [http://localhost:5678](http://localhost:5678)
   - You're ready to create workflows!

4. **Verify Ollama is running**
   ```bash
   make llm-list
   ```

## 📦 Services

### n8n (Port 5678)
- **Image**: n8nio/n8n:latest
- **Data**: Persisted in `n8n_data` volume
- **URL**: http://localhost:5678
- Workflow automation platform with visual editor

### Ollama (Port 11434)
- **Image**: ollama/ollama:latest
- **Data**: Persisted in `ollama_data` volume
- **GPU Support**: Automatic GPU acceleration for Apple Silicon/Metal
- Local LLM inference engine

## 🛠️ Available Commands

Use the Makefile for convenient commands:

```bash
make start           # Start all services
make stop            # Stop all services
make restart         # Restart all services
make logs            # View live logs
make open            # Open n8n in browser

make llm-list        # List available LLMs
make llm-pull llm=<model>  # Pull a new LLM model

make clean-volumes   # Remove data volumes
make clean-all       # Full cleanup (containers, volumes, images)
make fresh-start     # Clean rebuild from scratch
```

### Example: Pull a LLM Model
```bash
make llm-pull llm=mistral:latest
make llm-pull llm=neural-chat:7b
make llm-pull llm=sam860/granite-4.0:3.2b
```

## 🧠 Local LLM Models

Popular open-source models available on [Ollama](https://ollama.ai/library):
- **mistral** - Fast, efficient model
- **llama2** - Meta's open LLM
- **neural-chat** - Intel's optimized model
- **granite** - IBM's enterprise model
- **phi** - Microsoft's lightweight model

Download and run any model:
```bash
docker exec -it ollama ollama pull mistral:latest
docker exec -it ollama ollama run mistral:latest
```

## 🔗 Integration Files

### MCP Server for Snowflake
Configuration for connecting Snowflake through Model Context Protocol.

### Agent for Testing MCP
n8n workflow for testing MCP connections and Ollama integration.

## 📁 Project Structure

```
n8n-local-development/
├── docker-compose.yml          # Docker services definition
├── Makefile                     # Convenient commands
├── MCP Server for Snowflake.json # Snowflake MCP configuration
├── Agent for testing MCP.json    # MCP testing workflow
├── verify-gpu.sh                # GPU verification script
├── assets/                      # Images and resources
└── README.md                    # This file
```

## 🔍 GPU Acceleration

### macOS (Apple Silicon/Metal)
- **Automatic**: GPU acceleration is enabled by default
- Metal GPU support is automatically detected
- No special configuration needed

### Linux (NVIDIA)
For NVIDIA GPU support, modify `docker-compose.yml`:
```yaml
ollama:
  deploy:
    resources:
      reservations:
        devices:
          - driver: nvidia
            count: 1
            capabilities: [gpu]
```

## 🐛 Troubleshooting

### Services won't start
```bash
# Check if ports are already in use
lsof -i :5678  # n8n port
lsof -i :11434 # Ollama port

# Clean and restart
make clean-all
make fresh-start
```

### Ollama not responding
```bash
# Check Ollama container logs
docker logs ollama

# Verify Ollama is running
make llm-list

# Restart Ollama
docker restart ollama
```

### n8n not accessible
```bash
# Check n8n container status
docker ps | grep n8n

# View n8n logs
docker logs n8n
```

### GPU not detected
```bash
# Run GPU verification
./verify-gpu.sh
```

## 📚 Resources

- [n8n Documentation](https://docs.n8n.io/)
- [Ollama GitHub](https://github.com/ollama/ollama)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- [Snowflake SQL API](https://docs.snowflake.com/)

## 🤝 Contributing

Contributions are welcome! Feel free to submit issues and enhancement requests.

## 📄 License

This project is open source and available under the MIT License.

## 👤 Author

Created for local development and testing of n8n workflows with AI/ML capabilities.

---

**Happy Automating!** 🚀

Got issues? Check the [troubleshooting section](#-troubleshooting) or create an issue on GitHub.
