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
