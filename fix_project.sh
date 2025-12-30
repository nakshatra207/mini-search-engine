#!/bin/bash

echo "🔧 Fixing Mini Search Engine Project..."

# Create required folders
mkdir -p data index src

# Create fixed indexer.py
cat > src/indexer.py << 'EOF'
import os
import json
import re

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(BASE_DIR, "data")
INDEX_FILE = os.path.join(BASE_DIR, "index", "index.json")

def tokenize(text):
    return re.findall(r"[a-zA-Z]+", text.lower())

def build_index():
    index = {}

    if not os.path.exists(DATA_DIR):
        print("❌ Data directory not found:", DATA_DIR)
        return

    for filename in os.listdir(DATA_DIR):
        filepath = os.path.join(DATA_DIR, filename)

        if not os.path.isfile(filepath):
            continue

        with open(filepath, "r", encoding="utf-8") as f:
            words = tokenize(f.read())

        for word in words:
            index.setdefault(word, set()).add(filename)

    index = {k: list(v) for k, v in index.items()}
    os.makedirs(os.path.dirname(INDEX_FILE), exist_ok=True)

    with open(INDEX_FILE, "w") as f:
        json.dump(index, f, indent=2)

    print("✅ Index created successfully!")

if __name__ == "__main__":
    build_index()
EOF

echo "✔ indexer.py fixed."

# Create sample data if not exists
if [ ! -f data/doc1.txt ]; then
    echo "Linux is an open source operating system." > data/doc1.txt
fi

if [ ! -f data/doc2.txt ]; then
    echo "Search engines help users find information." > data/doc2.txt
fi

echo "✔ Sample documents ensured."

# Run indexer
python3 src/indexer.py

echo "🎉 DONE! Your search engine is fixed and ready."

