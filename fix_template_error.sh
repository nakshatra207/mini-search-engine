#!/bin/bash

echo "🔧 Fixing Flask Template Error..."

# Ensure required directories exist
mkdir -p templates
mkdir -p src
mkdir -p index
mkdir -p data

# Create index.html
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Mini Search Engine</title>
    <style>
        body {
            background-color: #111;
            color: #00ff99;
            font-family: monospace;
            padding: 40px;
        }
        input, button {
            padding: 8px;
            font-size: 16px;
        }
    </style>
</head>
<body>

<h1>🔍 Mini Web Search Engine</h1>

<form method="POST">
    <input type="text" name="query" placeholder="Search..." required>
    <button type="submit">Search</button>
</form>

{% if query %}
    <h3>Results for "{{ query }}":</h3>
    <ul>
        {% for r in results %}
            <li>{{ r }}</li>
        {% endfor %}
    </ul>
{% endif %}

</body>
</html>
EOF

echo "✅ index.html created in templates/"

# Create a safe web.py if missing
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request
import json
import os

app = Flask(__name__)

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INDEX_FILE = os.path.join(BASE_DIR, "index", "index.json")

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    query = ""

    if request.method == "POST":
        query = request.form.get("query", "").lower()
        if os.path.exists(INDEX_FILE):
            with open(INDEX_FILE) as f:
                index = json.load(f)
                results = index.get(query, [])

    return render_template("index.html", results=results, query=query)

if __name__ == "__main__":
    app.run(debug=True)
EOF

echo "✅ web.py fixed"

# Create sample data if missing
if [ ! -f data/doc1.txt ]; then
    echo "Linux is an open source operating system." > data/doc1.txt
fi

if [ ! -f data/doc2.txt ]; then
    echo "Search engines help users find information." > data/doc2.txt
fi

echo "✅ Sample data ready"

# Run indexer if exists
if [ -f src/indexer.py ]; then
    python3 src/indexer.py
fi

echo ""
echo "🎉 FIX COMPLETE!"
echo "➡ Run the server using:"
echo "   python3 src/web.py"
echo ""
echo "🌐 Then open: http://127.0.0.1:5000"

