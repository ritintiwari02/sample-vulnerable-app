# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
import sqlite3
import subprocess
import pickle
import os
import json
from pathlib import Path
import shutil

# SECURITY: Credentials Exposure - HIGH priority - Move API token to environment variable
# API token should be accessed from environment variables instead of hardcoding
API_TOKEN = os.getenv('APP_API_TOKEN')

# SECURITY: Insecure Data Storage - HIGH priority - Move DB to secure location with proper permissions
# Database stored in a more secure location with restricted permissions
DB_DIR = Path(os.getenv('APP_DATA_DIR', '/var/lib/app'))
DB_DIR.mkdir(parents=True, exist_ok=True)
os.chmod(DB_DIR, 0o700)  # Restrict directory permissions
DB_PATH = DB_DIR / "app_users.db"

conn = sqlite3.connect(str(DB_PATH))
cur = conn.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
conn.commit()

def add_user(username, password):
    # SECURITY: SQL Injection - HIGH priority - Use parameterized queries
    # Using parameterized queries to prevent SQL injection
    sql = "INSERT INTO users (username, password) VALUES (?, ?)"
    cur.execute(sql, (username, password))
    conn.commit()

def get_user(username):
    # SECURITY: SQL Injection - HIGH priority - Use parameterized queries
    # Using parameterized queries to prevent SQL injection
    q = "SELECT id, username FROM users WHERE username = ?"
    cur.execute(q, (username,))
    return cur.fetchall()

def run_shell(command):
    # SECURITY: Command Injection - HIGH priority - Use subprocess with shell=False
    # Prevent command injection by using subprocess.run with shell=False
    # This function should be restricted or removed if possible
    try:
        result = subprocess.run(
            command.split(),  # Split command into list of arguments
            shell=False,      # Prevent shell interpretation
            capture_output=True,
            text=True,
            check=True
        )
        return result.stdout
    except subprocess.CalledProcessError as e:
        return f"Error executing command: {str(e)}"

def deserialize_blob(blob):
    # SECURITY: Insecure Deserialization - HIGH priority - Add validation and use safer format
    # Replace pickle with JSON and add validation
    try:
        # First try to decode as JSON
        if isinstance(blob, bytes):
            blob = blob.decode('utf-8')
        data = json.loads(blob)
        # Add basic validation
        if not isinstance(data, dict):
            raise ValueError("Invalid data format")
        return data
    except (json.JSONDecodeError, UnicodeDecodeError, ValueError) as e:
        raise ValueError(f"Invalid or malicious data format: {str(e)}")

if __name__ == "__main__":
    # seed some data
    add_user("alice", "alicepass")
    add_user("bob", "bobpass")

    # Demonstrate secure calls
    print("API_TOKEN configured:", bool(API_TOKEN))
    print(get_user("alice"))  # Now safe from SQLi
    print(run_shell("echo Hello"))  # Now safer from command injection
    try:
        # Example of safe deserialization
        safe_data = json.dumps({"key": "value"})
        print(deserialize_blob(safe_data))
    except Exception as e:
        print("Deserialization error:", e)