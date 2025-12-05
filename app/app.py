# app/app.py

from flask import Flask
import os
import datetime

# Get the port from the environment variable set in user-data.sh
# Default to 8080 if not set, though it should be set by the ASG launch template
PORT = int(os.environ.get('PORT', 8080))
HOST = '0.0.0.0'

app = Flask(__name__)

@app.route('/')
def home():
    """
    Required endpoint: /
    Returns a simple text response.
    """
    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    message = f"Hello from the private EC2 instance! The current time is: {timestamp}. This server is running on port {PORT}."
    print(f"[{timestamp}] Request received for '/' endpoint.")
    return message, 200

@app.route('/health')
def health_check():
    """
    Required endpoint: /health
    Returns 'ok' for the ALB health check.
    """
    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    print(f"[{timestamp}] Health check received for '/health'. Returning 'ok'.")
    return "ok", 200

if __name__ == '__main__':
    print(f"Starting API server on {HOST}:{PORT}")
    # Using the built-in Flask run function for simplicity in this assignment context
    app.run(host=HOST, port=PORT)
