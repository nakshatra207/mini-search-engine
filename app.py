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
        .result { background:#1f1f1f; padding:15px; margin:15px 0; border-radius:8px; }
        a { color:#4da3ff; font-size:20px; text-decoration:none; }
        p { color:#ccc; }
    </style>
</head>
<body>

<h1>🔍 Mini Web Search</h1>

<form method="POST">
    <input name="q" placeholder="Search the web..." value="{{ query }}">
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
    url = "https://lite.duckduckgo.com/lite/"
    headers = {
        "User-Agent": "Mozilla/5.0",
        "Content-Type": "application/x-www-form-urlencoded"
    }

    data = {"q": query}
    r = requests.post(url, data=data, headers=headers, timeout=10)

    soup = BeautifulSoup(r.text, "html.parser")
    results = []

    for a in soup.select("a.result-link"):
        title = a.get_text()
        link = "https://duckduckgo.com" + a.get("href")
        results.append({
            "title": title,
            "link": link,
            "snippet": "Result from DuckDuckGo"
        })

    return results


@app.route("/", methods=["GET", "POST"])
def home():
    query = ""
    results = []
    if request.method == "POST":
        query = request.form.get("q")
        results = search_web(query)
    return render_template_string(HTML, results=results, query=query)


if __name__ == "__main__":
    app.run(debug=True)
