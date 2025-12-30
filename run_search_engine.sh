#!/bin/bash

echo "🚀 Setting up REAL Search Engine..."

# Create project folders
mkdir -p mini_search_engine
cd mini_search_engine || exit

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install --upgrade pip
pip install flask requests

# Create app.py
cat > app.py << 'EOF'
from flask import Flask, request, render_template_string
import requests
import os

app = Flask(__name__)

API_KEY = os.getenv("SERPER_API_KEY")

HTML = """
<!DOCTYPE html>
<html>
<head>
<title>Mini Search Engine</title>
<style>
body { background:#111; color:white; font-family:Arial; text-align:center; }
input { width:60%; padding:12px; font-size:18px; }
button { padding:12px 20px; font-size:18px; }
.result { margin:20px auto; width:70%; text-align:left; }
a { color:#4da3ff; font-size:18px; text-decoration:none; }
p { color:#ccc; }
</style>
</head>
<body>

<h1>🔍 Mini Search Engine</h1>

<form method="POST">
    <input name="query" placeholder="Search anything..." required>
    <button type="submit">Search</button>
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
"""

@app.route("/", methods=["GET", "POST"])
def home():
    results = []
    if request.method == "POST":
        q = request.form.get("query")
        headers = {
            "X-API-KEY": os.getenv("SERPER_API_KEY"),
            "Content-Type": "application/json"
        }
        res = requests.post(
            "https://google.serper.dev/search",
            headers=headers,
            json={"q": q}
        )
        if res.status_code == 200:
            results = res.json().get("organic", [])
    return render_template_string(HTML, results=results)

if __name__ == "__main__":
    app.run(debug=True)
EOF

# Ask for API key
echo ""
read -p "🔑 Enter your SERPER API KEY: " APIKEY
export SERPER_API_KEY="$APIKEY"

echo ""
echo "✅ DONE!"
echo "🌍 Open browser → http://127.0.0.1:5000"
echo "🚀 Search like Google!"
echo ""

python app.py

