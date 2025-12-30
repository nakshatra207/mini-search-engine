#!/bin/bash

echo "🔧 Fixing Mini Search Engine (Full Auto Mode)..."

# Create folders
mkdir -p src templates data

# -------------------------------
# Create indexer.py
# -------------------------------
cat > src/indexer.py << 'EOF'
import os
from sklearn.feature_extraction.text import TfidfVectorizer

DATA_DIR = "data"

def search(query):
    docs = []
    files = []

    for f in os.listdir(DATA_DIR):
        if f.endswith(".txt"):
            with open(os.path.join(DATA_DIR, f), "r", encoding="utf-8") as file:
                docs.append(file.read())
                files.append(f)

    if not docs:
        return []

    vectorizer = TfidfVectorizer(stop_words="english")
    matrix = vectorizer.fit_transform(docs)
    query_vec = vectorizer.transform([query])

    scores = (matrix @ query_vec.T).toarray().flatten()
    results = sorted(zip(files, scores), key=lambda x: x[1], reverse=True)

    return results
EOF

# -------------------------------
# Create Flask App
# -------------------------------
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request
from indexer import search

app = Flask(__name__)

@app.route("/", methods=["GET", "POST"])
def home():
    query = ""
    results = []

    if request.method == "POST":
        query = request.form.get("query", "")
        results = search(query)

    return render_template("index.html", query=query, results=results)

if __name__ == "__main__":
    app.run(debug=True)
EOF

# -------------------------------
# Create HTML Template
# -------------------------------
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Mini Search Engine</title>
    <style>
        body { background:#111; color:#eee; font-family:Arial; padding:40px; }
        input { padding:10px; width:60%; }
        button { padding:10px; }
        .result { background:#222; margin-top:10px; padding:10px; }
    </style>
</head>
<body>

<h1>🔍 Mini Search Engine</h1>

<form method="POST">
    <input name="query" placeholder="Search..." value="{{ query }}">
    <button type="submit">Search</button>
</form>

{% for file, score in results %}
    <div class="result">
        <b>{{ file }}</b><br>
        Score: {{ "%.4f"|format(score) }}
    </div>
{% endfor %}

</body>
</html>
EOF

# -------------------------------
# Sample data
# -------------------------------
echo "Python is a programming language." > data/python.txt
echo "Linux is an open source operating system." > data/linux.txt
echo "Search engines rank documents using algorithms." > data/search.txt

# -------------------------------
# Install dependencies
# -------------------------------
pip install flask scikit-learn

echo ""
echo "✅ ALL FIXED!"
echo "👉 Run:  python src/web.py"
echo "🌐 Open: http://127.0.0.1:5000"

