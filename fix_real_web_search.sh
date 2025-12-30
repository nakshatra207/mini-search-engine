#!/bin/bash

echo "🚀 Setting up REAL WEB SEARCH ENGINE..."

# Create folders
mkdir -p src templates data

# Install dependencies
pip install --quiet flask requests beautifulsoup4

# ------------------------------
# indexer.py (REAL WEB SEARCH)
# ------------------------------
cat > src/indexer.py << 'EOF'
import requests
from bs4 import BeautifulSoup

def search(query):
    url = "https://duckduckgo.com/html/"
    headers = {"User-Agent": "Mozilla/5.0"}
    data = {"q": query}

    r = requests.post(url, data=data, headers=headers)
    soup = BeautifulSoup(r.text, "html.parser")

    results = []

    for res in soup.select(".result"):
        title = res.select_one(".result__title")
        link = res.find("a", href=True)
        snippet = res.select_one(".result__snippet")

        if title and link:
            results.append({
                "title": title.get_text(strip=True),
                "link": link["href"],
                "snippet": snippet.get_text(strip=True) if snippet else ""
            })

    return results
EOF

# ------------------------------
# Flask Web App
# ------------------------------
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

# ------------------------------
# HTML Frontend
# ------------------------------
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Real Web Search</title>
    <style>
        body { background:#121212; color:white; font-family:Arial; padding:30px; }
        input { width:70%; padding:12px; font-size:16px; }
        button { padding:12px; }
        .result { margin-top:20px; background:#1f1f1f; padding:15px; border-radius:6px; }
        a { color:#4da3ff; text-decoration:none; }
    </style>
</head>
<body>

<h1>🌍 Real Web Search Engine</h1>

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

echo "✅ DONE!"
echo "➡ Run with:  python src/web.py"
echo "🌐 Open: http://127.0.0.1:5000"

