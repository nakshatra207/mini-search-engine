#!/bin/bash

echo "🚀 Setting up REAL Web Search Engine (Google-powered)..."

# Create folders
mkdir -p src templates

# -------------------------------
# Install dependencies
# -------------------------------
pip install flask requests

# -------------------------------
# Create indexer.py
# -------------------------------
cat > src/indexer.py << 'EOF'
import requests
import os

API_KEY = os.getenv("SERPER_API_KEY")

def search(query):
    url = "https://google.serper.dev/search"
    headers = {
        "X-API-KEY": API_KEY,
        "Content-Type": "application/json"
    }

    payload = {
        "q": query,
        "num": 10
    }

    response = requests.post(url, headers=headers, json=payload)
    data = response.json()

    results = []
    for item in data.get("organic", []):
        results.append({
            "title": item.get("title"),
            "link": item.get("link"),
            "snippet": item.get("snippet")
        })

    return results
EOF

# -------------------------------
# Flask App
# -------------------------------
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request
from indexer import search

app = Flask(__name__)

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    query = ""

    if request.method == "POST":
        query = request.form.get("query")
        results = search(query)

    return render_template("index.html", results=results, query=query)

if __name__ == "__main__":
    app.run(debug=True)
EOF

# -------------------------------
# HTML Template
# -------------------------------
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Real Web Search</title>
    <style>
        body { background:#111; color:white; font-family:Arial; padding:30px; }
        input { width:70%; padding:12px; font-size:16px; }
        button { padding:12px; }
        .result { background:#1c1c1c; padding:15px; margin-top:15px; }
        a { color:#4da3ff; text-decoration:none; }
    </style>
</head>
<body>

<h1>🌐 Real Web Search</h1>

<form method="POST">
    <input name="query" placeholder="Search the internet..." value="{{ query }}">
    <button>Search</button>
</form>

{% for r in results %}
<div class="result">
    <a href="{{ r.link }}" target="_blank"><b>{{ r.title }}</b></a>
    <p>{{ r.snippet }}</p>
</div>
{% endfor %}

</body>
</html>
EOF

echo ""
echo "✅ SETUP COMPLETE!"
echo ""
echo "🔑 IMPORTANT:"
echo "Run this BEFORE starting the app:"
echo "export SERPER_API_KEY='YOUR_API_KEY_HERE'"
echo ""
echo "▶ Start server:"
echo "python src/web.py"
echo ""
echo "🌍 Open: http://127.0.0.1:5000"

