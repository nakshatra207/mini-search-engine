#!/bin/bash

echo "🔧 Fixing Flask Template Error..."

# Create required folders
mkdir -p src/templates
mkdir -p data
mkdir -p index

# Create index.html inside correct folder
cat > src/templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Mini Search Engine</title>
    <style>
        body {
            background: #111;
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
<h3>Results for "{{ query }}"</h3>
<ul>
{% for r in results %}
    <li>{{ r }}</li>
{% endfor %}
</ul>
{% endif %}

</body>
</html>
EOF

# Fix web.py
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request
import os, json

app = Flask(__name__, template_folder="templates")

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INDEX_FILE = os.path.join(BASE_DIR, "index", "index.json")

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    query = ""

    if request.method == "POST":
        query = request.form.get("query", "")
        if os.path.exists(INDEX_FILE):
            with open(INDEX_FILE) as f:
                index = json.load(f)
                results = index.get(query.lower(), [])

    return render_template("index.html", results=results, query=query)

if __name__ == "__main__":
    app.run(debug=True)
EOF

# Create sample data
echo "Linux is an open source operating system." > data/doc1.txt
echo "Search engines help users find information." > data/doc2.txt

echo "✅ FIX COMPLETE"
echo "👉 Run: python3 src/web.py"

