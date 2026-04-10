#!/bin/zsh

cd "$(dirname "$0")/.."

echo "🔧 Setting up AstronomyApp"
echo ""

PROJECT_ROOT=$(pwd)
HOOKS_DIR="${PROJECT_ROOT}/hooks"

echo "🔍 Checking dependencies..."
if ! command -v swift-format &> /dev/null; then
  echo ""
  echo "❌ swift-format not found in PATH"
  echo ""
  echo "Install from: https://github.com/apple/swift-format"
  echo ""
  echo "Or via Homebrew:"
  echo "  brew install swift-format"
  echo ""
  exit 1
else
  VERSION=$(swift-format --version)
  echo "✅ swift-format found: $VERSION"
fi

echo ""
echo "Configuring git hooks..."
git config core.hooksPath hooks
echo "✅ Git hooks configured to use hooks/"

echo ""
echo "📋 Available commands:"
echo "   ./scripts/format.sh     - Format Swift files"
echo "   ./scripts/lint.sh       - Lint Swift code"
echo ""
echo "🚀 Setup complete!"


