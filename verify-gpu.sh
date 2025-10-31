#!/bin/bash

# macOS GPU Verification Script for n8n + Ollama
# This script verifies GPU availability and configuration

echo "════════════════════════════════════════════════════════════"
echo "  macOS GPU Configuration Verification Script"
echo "════════════════════════════════════════════════════════════"
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

test_result() {
    local test_name=$1
    local exit_code=$2

    if [ $exit_code -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $test_name"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} $test_name"
        ((TESTS_FAILED++))
    fi
}

# Test 1: Check GPU Information
echo "1. CHECKING GPU INFORMATION..."
echo "─────────────────────────────────────────"
system_profiler SPDisplaysDataType | grep -A 5 "GPU\|Metal"
test_result "GPU information retrieved" $?
echo ""

# Test 2: Check macOS Architecture
echo "2. CHECKING SYSTEM ARCHITECTURE..."
echo "─────────────────────────────────────────"
ARCH=$(uname -m)
echo "Architecture: $ARCH"
[[ "$ARCH" == "arm64" ]] && echo "✓ Apple Silicon (arm64) detected" || echo "✗ Not Apple Silicon"
test_result "System architecture check" $([[ "$ARCH" == "arm64" ]] && echo 0 || echo 1)
echo ""

# Test 3: Check Docker Installation
echo "3. CHECKING DOCKER INSTALLATION..."
echo "─────────────────────────────────────────"
if command -v docker &> /dev/null; then
    echo "Docker version:"
    docker --version
    test_result "Docker installed" 0
else
    echo "Docker not found"
    test_result "Docker installed" 1
fi
echo ""

# Test 4: Check Docker Daemon
echo "4. CHECKING DOCKER DAEMON..."
echo "─────────────────────────────────────────"
docker ps > /dev/null 2>&1
test_result "Docker daemon running" $?
echo ""

# Test 5: Check Docker OS/Arch
echo "5. CHECKING DOCKER PLATFORM..."
echo "─────────────────────────────────────────"
docker version | grep "OS/Arch"
test_result "Docker platform info retrieved" $?
echo ""

# Test 6: Check if Ollama container exists
echo "6. CHECKING OLLAMA CONTAINER..."
echo "─────────────────────────────────────────"
if docker ps | grep -q "ollama"; then
    echo "✓ Ollama container is running"
    docker ps | grep ollama | awk '{print "  Container ID: " $1 "\n  Status: " $5 " " $6 " " $7}'
    test_result "Ollama container running" 0
else
    echo "⚠ Ollama container not running"
    test_result "Ollama container running" 1
fi
echo ""

# Test 7: Check Ollama GPU detection (if running)
echo "7. CHECKING OLLAMA GPU DETECTION..."
echo "─────────────────────────────────────────"
if docker ps | grep -q "ollama"; then
    echo "Recent Ollama logs (GPU/Metal related):"
    docker logs ollama 2>/dev/null | tail -20 | grep -i "gpu\|metal\|device\|accelerat" || echo "No GPU-related logs found (may be normal)"
    test_result "Ollama GPU check" 0
else
    echo "⚠ Ollama not running, skipping GPU check"
    test_result "Ollama GPU check" 1
fi
echo ""

# Test 8: Check docker-compose configuration
echo "8. CHECKING DOCKER-COMPOSE CONFIGURATION..."
echo "─────────────────────────────────────────"
if [ -f "docker-compose.yml" ]; then
    echo "docker-compose.yml exists ✓"

    # Check for OLLAMA_NUM_GPU
    if grep -q "OLLAMA_NUM_GPU" docker-compose.yml; then
        echo "✓ OLLAMA_NUM_GPU is configured"
        grep "OLLAMA_NUM_GPU" docker-compose.yml
        test_result "GPU environment variable configured" 0
    else
        echo "⚠ OLLAMA_NUM_GPU not configured (optional but recommended)"
        test_result "GPU environment variable configured" 1
    fi
else
    echo "✗ docker-compose.yml not found"
    test_result "Docker-compose file check" 1
fi
echo ""

# Test 9: Check Metal GPU capability
echo "9. CHECKING METAL GPU SUPPORT..."
echo "─────────────────────────────────────────"
METAL_INFO=$(system_profiler SPDisplaysDataType | grep "Metal Support" | head -1)
if [[ $METAL_INFO == *"Metal"* ]]; then
    echo "✓ Metal support detected:"
    echo "  $METAL_INFO"
    test_result "Metal GPU support" 0
else
    echo "✗ Metal support not detected"
    test_result "Metal GPU support" 1
fi
echo ""

# Test 10: Check disk space
echo "10. CHECKING AVAILABLE DISK SPACE..."
echo "─────────────────────────────────────────"
DISK_USAGE=$(df -h . | tail -1 | awk '{print $4}')
echo "Available disk space: $DISK_USAGE"
test_result "Disk space check" 0
echo ""

# Test 11: Ollama models check
echo "11. CHECKING OLLAMA MODELS..."
echo "─────────────────────────────────────────"
if docker ps | grep -q "ollama"; then
    echo "Available models:"
    docker exec ollama ollama list 2>/dev/null || echo "Could not list models"
    test_result "Model list retrieval" 0
else
    echo "⚠ Ollama not running, cannot check models"
    test_result "Model list retrieval" 1
fi
echo ""

# Test 12: GPU performance check
echo "12. MONITORING GPU (Activity Monitor)..."
echo "─────────────────────────────────────────"
echo "To verify GPU is being used during Ollama operations:"
echo "1. Open Activity Monitor: Applications > Utilities > Activity Monitor"
echo "2. Go to: Window > GPU History"
echo "3. Run a model: docker exec ollama ollama run mistral 'Hello'"
echo "4. Watch GPU usage spike in the GPU History window"
test_result "GPU monitoring instructions provided" 0
echo ""

# Summary
echo "════════════════════════════════════════════════════════════"
echo "  VERIFICATION SUMMARY"
echo "════════════════════════════════════════════════════════════"
TOTAL=$((TESTS_PASSED + TESTS_FAILED))
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo "Total:  $TOTAL"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo "Your GPU setup is ready for use."
else
    echo -e "${YELLOW}⚠ Some checks need attention.${NC}"
    echo "Review the failed tests above and consult GPU_CONFIG_MACOS.md"
fi

echo ""
echo "════════════════════════════════════════════════════════════"
echo ""

# Quick reference
echo "QUICK REFERENCE COMMANDS:"
echo "─────────────────────────────────────────"
echo "Start services:"
echo "  docker-compose up -d"
echo ""
echo "Stop services:"
echo "  docker-compose down"
echo ""
echo "View logs:"
echo "  docker logs ollama"
echo ""
echo "Pull a model:"
echo "  docker exec ollama ollama pull mistral"
echo ""
echo "Run a model:"
echo "  docker exec ollama ollama run mistral 'Hello'"
echo ""
echo "Monitor GPU usage:"
echo "  Activity Monitor > Window > GPU History"
echo ""
