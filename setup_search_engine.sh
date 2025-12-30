#!/bin/bash

echo "🚀 Setting up Full Web Search Engine..."

# Create project folders
mkdir -p mini_search_engine/templates
cd mini_search_engine || exit

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install flask requests beautifulsoup4

# Create app.py
cat << 'EOF' > app.py
from flask import Flask, render_template, request
import requests
from bs4 import BeautifulSoup

app = Flask(__name__)

HEADERS = {"User-Agent": "Mozilla/5.0"}

def search_web(query, pages=3):
    results = []
    for page in range(pages):
        url = f"https://html.duckduckgo.com/html/?q={query}&s={page*30}"
        r = requests.get(url, headers=HEADERS)
        soup = BeautifulSoup(r.text, "html.parser")

        for item in soup.select(".result"):
            title = item.select_one(".result__a")
            snippet = item.select_one(".result__snippet")
            if title:
                results.append({
                    "title": title.text,
                    "link": title["href"],
                    "snippet": snippet.text if snippet else ""
                })
    return results


@app.route("/", methods=["GET", "POST"])
def home():
    query = ""
    results = []
    if request.method == "POST":
        query = request.form.get("q")
        results = search_web(query)
    return render_template("index.html", results=results, query=query)


if __name__ == "__main__":
    app.run(debug=True)
EOF

# Create HTML template
cat << 'EOF' > templates/index.html
<!DOCTYPE html>
<html>
<head>
    <title>Mini Search Engine</title>
    <style>
        body { background:#121212; color:white; font-family:Arial; padding:30px; }
        input { width:65%; padding:12px; font-size:18px; }
        button { padding:12px; font-size:18px; cursor:pointer; }
        .result { margin:20px 0; background:#1e1e1e; padding:15px; border-radius:8px; }
        a { color:#4ea3ff; font-size:20px; text-decoration:none; }
        p { color:#ccc; }
    </style>
</head>
<body>

<h1>🔍 Mini Search Engine</h1>

<form method="POST">
    <input name="q" placeholder="Search anything..." value="{{ query }}">
    <button>Search</button>
</form>

<hr>

{% for r in results %}
<div class="result">
    <a href="{{ r.link }}" target="_blank">{{ r.title }}</a>
    <p>{{ r.snippet }}</p>
</div>
{% endfor %}

</body>
</html>
EOF

echo "✅ Setup complete!"
echo "▶ Run with:"
echo "   source venv/bin/activate"
echo "   python app.py"
echo "🌐 Open: http://127.0.0.1:5000"

