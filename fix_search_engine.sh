#!/bin/bash

echo "🚀 Setting up WORKING Search Engine..."

mkdir -p src templates

python3 -m venv venv
source venv/bin/activate

pip install flask requests

cat << 'EOF' > src/web.py
from flask import Flask, render_template, request
import requests

app = Flask(__name__)

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    query = ""

    if request.method == "POST":
        query = request.form.get("q")

        url = "https://en.wikipedia.org/w/api.php"
        params = {
            "action": "query",
            "list": "search",
            "srsearch": query,
            "format": "json"
        }

        r = requests.get(url, params=params)
        data = r.json()

        for item in data["query"]["search"]:
            results.append({
                "title": item["title"],
                "snippet": item["snippet"]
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
        h3 { color:#4ea1ff; }
    </style>
</head>
<body>

<h1>🔍 Mini Search Engine</h1>

<form method="POST">
    <input name="q" placeholder="Search anything..." required>
    <button>Search</button>
</form>

{% for r in results %}
<div class="result">
    <h3>{{ r.title }}</h3>
    <p>{{ r.snippet | safe }}</p>
</div>
{% endfor %}

</body>
</html>
EOF

echo "✅ DONE!"
echo "Run:"
echo "source venv/bin/activate"
echo "python src/web.py"
