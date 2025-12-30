#!/bin/bash

echo "🔧 Fixing Flask Method Not Allowed Error..."

# Ensure folders exist
mkdir -p src

# Overwrite web.py with fixed version
cat > src/web.py << 'EOF'
from flask import Flask, render_template, request, jsonify
from indexer import search

app = Flask(__name__)

@app.route("/", methods=["GET"])
def home():
    return render_template("index.html")

@app.route("/search", methods=["GET", "POST"])
def do_search():
    query = ""

    if request.method == "POST":
        query = request.json.get("query", "")
    else:
        query = request.args.get("q", "")

    results = search(query) if query else []
    return jsonify(results)

if __name__ == "__main__":
    app.run(debug=True)
EOF

echo "✅ Flask route fixed!"
echo "👉 Run the server using:"
echo "   python src/web.py"
echo "🌐 Open: http://127.0.0.1:5000"

