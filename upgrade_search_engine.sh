#!/bin/bash

echo "🚀 Upgrading Mini Search Engine..."

# Ensure folders exist
mkdir -p templates static/js data

# -------------------------------
# 1️⃣ Install dependencies
# -------------------------------
pip install --quiet scikit-learn flask

# -------------------------------
# 2️⃣ Create indexer.py
# -------------------------------
cat > src/indexer.py << 'EOF'
import os
from sklearn.feature_extraction.text import TfidfVectorizer

DATA_DIR = "data"

def load_documents():
    docs, files = [], []
    for f in os.listdir(DATA_DIR):
        if f.endswith(".txt"):
            with open(os.path.join(DATA_DIR, f), "r", encoding="utf-8") as file:
                docs.append(file.read())
                files.append(f)
    return docs, files

def search(query):
    docs, files = load_documents()
    if not docs:
        return []

    vectorizer = TfidfVectorizer(stop_words="english")
    matrix = vectorizer.fit_transform(docs)
    query_vec = vectorizer.transform([query])

    scores = (matrix @ query_vec.T).toarray().flatten()
    ranked = sorted(zip(files, scores), key=lambda x: x[1], reverse=True)

    return [r for r in ranked if r[1] > 0]
EOF

# -------------------------------
# 3️⃣ Flask Backend
# -------------------------------
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request, jsonify
from indexer import search

app = Flask(__name__)

@app.route("/", methods=["GET"])
def home():
    return render_template("index.html")

@app.route("/search", methods=["POST"])
def do_search():
    query = request.json.get("query", "")
    results = search(query)
    return jsonify(results)

if __name__ == "__main__":
    app.run(debug=True)
EOF

# -------------------------------
# 4️⃣ HTML + AJAX frontend
# -------------------------------
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Smart Search Engine</title>
    <style>
        body { background:#111; color:#eee; font-family:Arial; padding:40px; }
        input { width:60%; padding:10px; }
        .result { background:#222; padding:10px; margin-top:10px; }
    </style>
</head>
<body>

<h1>🔍 Smart Search Engine</h1>

<input id="query" placeholder="Type to search..." onkeyup="search()">

<div id="results"></div>

<script>
async function search() {
    const q = document.getElementById("query").value;
    const res = await fetch("/search", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({query: q})
    });
    const data = await res.json();
    let html = "";
    data.forEach(r => {
        html += `<div class="result"><b>${r[0]}</b> — score: ${r[1].toFixed(3)}</div>`;
    });
    document.getElementById("results").innerHTML = html;
}
</script>

</body>
</html>
EOF

# -------------------------------
# 5️⃣ Sample data
# -------------------------------
mkdir -p data
echo "Python is a powerful programming language." > data/python.txt
echo "Linux is open source and secure." > data/linux.txt
echo "Search engines index and rank documents." > data/search.txt

echo "✅ Upgrade Complete!"
echo "👉 Run: python src/web.py"
echo "🌐 Open: http://127.0.0.1:5000"
