import os
import re

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "data")

def build_index():
    index = {}

    if not os.path.exists(DATA_DIR):
        print("❌ data folder not found")
        return index

    for file in os.listdir(DATA_DIR):
        path = os.path.join(DATA_DIR, file)
        if os.path.isfile(path):
            with open(path, "r", encoding="utf-8") as f:
                words = re.findall(r'\w+', f.read().lower())
                for word in words:
                    index.setdefault(word, set()).add(file)

    return index
