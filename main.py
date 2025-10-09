# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
import sqlite3
import subprocess
import pickle
import os

# FIXED: Move API token to environment variables (Issue 1 - Credentials Exposure)
# Previously: API_TOKEN = "AKIAEXAMPLERAWTOKEN12345"
API_TOKEN = os.getenv("API_TOKEN", "")  # Use environment variable instead of hardcoded value

# simple SQLite DB on local disk (Issue 2: insecure storage + lack of access control)
DB_PATH = "/tmp/app_users.db"
conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
conn.commit()

def add_user(username, password):
    # FIXED: SQL injection vulnerability via string formatting (Issue 3)
    # Previously: sql = "INSERT INTO users (username, password) VALUES ('%s', '%s')" % (username, password)
    # Now using parameterized queries to prevent SQL injection
    sql = "INSERT INTO users (username, password) VALUES (?, ?)"
    cur.execute(sql, (username, password))
    conn.commit()

def get_user(username):
    # FIXED: SQL injection vulnerability again (Issue 3)
    # Previously: q = "SELECT id, username FROM users WHERE username = '%s'" % username
    # Now using parameterized queries to prevent SQL injection
    q = "SELECT id, username FROM users WHERE username = ?"
    cur.execute(q, (username,))
    return cur.fetchall()

def run_shell(command):
    # TODO: SECURITY ISSUE - command injection risk if command includes unsanitized input (Issue 4)
    # This function remains vulnerable to command injection and requires manual review
    # Recommendation: Implement input validation and use subprocess with shell=False
    return subprocess.getoutput(command)

def deserialize_blob(blob):
    # TODO: SECURITY ISSUE - insecure deserialization of untrusted data (Issue 5)
    # This function remains vulnerable to arbitrary code execution via pickle
    # Recommendation: Replace pickle with JSON or implement safe deserialization
    return pickle.loads(blob)

if __name__ == "__main__":
    # seed some data
    add_user("alice", "alicepass")
    add_user("bob", "bobpass")

    # Demonstrate risky calls
    print("API_TOKEN in use:", API_TOKEN if API_TOKEN else "Not set (using environment variable)")
    print(get_user("alice' OR '1'='1"))  # demonstrates SQLi payload - now safely handled
    print(run_shell("echo Hello && whoami"))
    try:
        # attempting to deserialize an arbitrary blob (will likely raise)
        deserialize_blob(b"not-a-valid-pickle")
    except Exception as e:
        print("Deserialization error:", e)