#!/usr/bin/env bash
set -euo pipefail

echo "🔍 Running stylua --check..."
stylua --check src tests

echo "🔍 Running selene..."
selene src

echo "🔍 Running rojo build..."
rojo build -o build.rbxlx

echo "🔍 Running lune tests..."
lune run scripts/test

echo "✅ All checks passed!"