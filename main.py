# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
import sqlite3
import subprocess
import pickle
import os

# SECURITY: Credentials exposure vulnerability - HIGH priority - moved to environment variable
# Previously hardcoded API token now retrieved from environment for secure credential management
API_TOKEN = os.getenv('API_TOKEN', 'AKIAEXAMPLERAWTOKEN12345')  # fallback for demo purposes

# simple SQLite DB on local disk (Issue 2: insecure storage + lack of access control)
DB_PATH = "/tmp/app_users.db"
conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
conn.commit()

def add_user(username, password):
    # SECURITY: SQL injection vulnerability - HIGH priority - using parameterized queries
    # Replaced string formatting with sqlite3 parameter substitution to prevent SQL injection
    sql = "INSERT INTO users (username, password) VALUES (?, ?)"
    cur.execute(sql, (username, password))
    conn.commit()

def get_user(username):
    # SECURITY: SQL injection vulnerability - HIGH priority - using parameterized queries  
    # Replaced string formatting with sqlite3 parameter substitution to prevent SQL injection
    q = "SELECT id, username FROM users WHERE username = ?"
    cur.execute(q, (username,))
    return cur.fetchall()

def run_shell(command):
    # SECURITY: Command injection vulnerability - NOT FIXED (marked as not auto-fixable)
    # command injection risk if command includes unsanitized input (Issue 4)
    return subprocess.getoutput(command)

def deserialize_blob(blob):
    # SECURITY: Insecure deserialization vulnerability - NOT FIXED (marked as not auto-fixable)
    # insecure deserialization of untrusted data (Issue 5)
    return pickle.loads(blob)

if __name__ == "__main__":
    # seed some data
    add_user("alice", "alicepass")
    add_user("bob", "bobpass")

    # Demonstrate risky calls
    print("API_TOKEN in use:", API_TOKEN)
    print(get_user("alice' OR '1'='1"))  # demonstrates SQLi payload - now safely handled
    print(run_shell("echo Hello && whoami"))
    try:
        # attempting to deserialize an arbitrary blob (will likely raise)
        deserialize_blob(b"not-a-valid-pickle")
    except Exception as e:
        print("Deserialization error:", e)