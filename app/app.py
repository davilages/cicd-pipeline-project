import os
import socket

from flask import Flask, jsonify
import redis

app = Flask(__name__)

cache = redis.Redis(
    host=os.environ.get("REDIS_HOST", "redis"),
    port=int(os.environ.get("REDIS_PORT", "6379")),
    decode_responses=True,
)


@app.route("/")
def index():
    visits = cache.incr("visits")
    return jsonify(
        message="Hello from the CI/CD pipeline!",
        visits=visits,
        container=socket.gethostname(),
    )


@app.route("/health")
def health():
    try:
        cache.ping()
        return jsonify(status="ok", redis="connected")
    except redis.exceptions.ConnectionError:
        return jsonify(status="error", redis="unreachable"), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
