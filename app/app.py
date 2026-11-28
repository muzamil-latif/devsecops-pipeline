from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return jsonify(message="devsecops-pipeline demo", version="1.0.0")


@app.route("/healthz")
def health():
    return jsonify(status="ok")
