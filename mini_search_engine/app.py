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
