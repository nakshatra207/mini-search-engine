#!/bin/bash

echo "🚀 Fixing and rebuilding Search Engine..."

# Create app file
cat > app.py << 'EOF'
from flask import Flask, request, render_template_string
import requests
from bs4 import BeautifulSoup

app = Flask(__name__)

HTML = """
<!DOCTYPE html>
<html>
<head>
    <title>Mini Search Engine</title>
    <style>
        body { background:#111; color:white; font-family:Arial; padding:30px; }
        input { width:70%; padding:12px; font-size:18px; }
        button { padding:12px; font-size:18px; }
        .result { background:#1e1e1e; padding:15px; margin-top:15px; border-radius:8px; }
        a { color:#4da3ff; font-size:20px; text-decoration:none; }
    </style>
</head>
<body>

<h1>🔍 Mini Search Engine</h1>

<form method="POST">
    <input name="q" placeholder="Search the web..." value="{{query}}">
    <button>Search</button>
</form>

{% for r in results %}
<div class="result">
    <a href="{{ r.link }}" target="_blank">{{ r.title }}</a>
    <p>{{ r.snippet }}</p>
</div>
{% endfor %}

</body>
</html>
"""

def search_web(query):
    url = "https://html.duckduckgo.com/html/?q=" + query
    headers = {"User-Agent": "Mozilla/5.0"}
    r = requests.get(url, headers=headers, timeout=10)

    soup = BeautifulSoup(r.text, "html.parser")
    results = []

    for item in soup.select(".result"):
        title = item.select_one(".result__a")
        snippet = item.select_one(".result__snippet")
        if title:
            results.append({
                "title": title.text.strip(),
                "link": title["href"],
                "snippet": snippet.text.strip() if snippet else ""
            })
    return results


@app.route("/", methods=["GET", "POST"])
def home():
    query = ""
    results = []
    if request.method == "POST":
        query = request.form.get("q", "")
        results = search_web(query)
    return render_template_string(HTML, results=results, query=query)


if __name__ == "__main__":
    app.run(debug=True)
EOF

echo "✅ Search engine fixed successfully!"
echo "▶ Run with: python app.py"
