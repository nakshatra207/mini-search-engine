import requests
import os

API_KEY = os.getenv("SERPER_API_KEY")

def search(query):
    url = "https://google.serper.dev/search"
    headers = {
        "X-API-KEY": API_KEY,
        "Content-Type": "application/json"
    }

    payload = {
        "q": query,
        "num": 10
    }

    response = requests.post(url, headers=headers, json=payload)
    data = response.json()

    results = []
    for item in data.get("organic", []):
        results.append({
            "title": item.get("title"),
            "link": item.get("link"),
            "snippet": item.get("snippet")
        })

    return results
