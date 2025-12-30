#!/bin/bash

mkdir -p src templates

cat << 'EOF' > src/web.py
from flask import Flask, request, render_template
import requests
from bs4 import BeautifulSoup

app = Flask(__name__)

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    query = ""

    if request.method == "POST":
        query = request.form.get("q")

        url = "https://duckduckgo.com/html/"
        headers = {"User-Agent": "Mozilla/5.0"}
        data = {"q": query}

        res = requests.post(url, data=data, headers=headers)
        soup = BeautifulSoup(res.text, "html.parser")

        for r in soup.select(".result"):
            title = r.select_one(".result__a")
            snippet = r.select_one(".result__snippet")
            if title:
                results.append({
                    "title": title.get_text(),
                    "link": title["href"],
                    "snippet": snippet.get_text() if snippet else ""
                })

    return render_template("index.html", results=results, query=query)

if __name__ == "__main__":
    app.run(debug=True)
EOF

cat << 'EOF' > templates/index.html
<!DOCTYPE html>
<html>
<head>
  <title>Mini Search Engine</title>
  <style>
    body { background:#111; color:white; font-family:Arial; padding:30px; }
    input { width:70%; padding:14px; font-size:18px; }
    button { padding:14px; font-size:18px; }
    .result { margin:20px 0; }
    a { color:#4ea1ff; font-size:20px; }
  </style>
</head>
<body>

<h1>🔎 Real Web Search</h1>

<form method="POST">
  <input name="q" placeholder="Search the web..." required>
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
EOF

pip install flask beautifulsoup4 requests

python src/web.py

