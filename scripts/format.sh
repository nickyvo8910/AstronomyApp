#!/bin/zsh

cd "$(dirname "$0")/.."

if [ $# -eq 0 ]; then
  # Format all Swift files in AstronomyApp
  echo "Formatting all Swift files..."
  swift-format -i -r AstronomyApp/AstronomyApp
  echo "✅ Formatting complete"
else
  # Format specific files
  for file in "$@"; do
    echo "Formatting $file..."
    swift-format -i "$file"
  done
  echo "✅ Formatting complete"
fi
