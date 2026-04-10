#!/bin/zsh

cd "$(dirname "$0")/.."

if [ $# -eq 0 ]; then
  # Lint all Swift files in AstronomyApp
  echo "Linting all Swift files..."
  swift-format lint -r AstronomyApp/AstronomyApp
  EXIT_CODE=$?
else
  # Lint specific files
  for file in "$@"; do
    echo "Linting $file..."
    swift-format lint "$file"
    EXIT_CODE=$?
  done
fi

if [ $EXIT_CODE -eq 0 ]; then
  echo "✅ Linting passed"
else
  echo "❌ Linting failed"
fi

exit $EXIT_CODE
