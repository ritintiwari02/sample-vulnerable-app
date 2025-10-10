# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
import sqlite3
import subprocess
import pickle
import os

# SECURITY: Credentials Exposure vulnerability - HIGH priority - prevents exposure of sensitive tokens in source code
# Fixed: Use environment variable instead of hardcoded API token
API_TOKEN = os.getenv('API_TOKEN', 'default-token-for-testing')

# SECURITY: Insecure Database Configuration - MEDIUM priority - prevents unauthorized access to database files
# Fixed: Use secure database location with proper permissions instead of world-readable /tmp
DB_PATH = os.path.expanduser("~/.config/app/users.db")
# Ensure directory exists with proper permissions
os.makedirs(os.path.dirname(DB_PATH), mode=0o700, exist_ok=True)

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
conn.commit()

def add_user(username, password):
    # SECURITY: SQL Injection vulnerability - HIGH priority - prevents malicious query execution
    # Fixed: Use parameterized queries instead of string formatting
    sql = "INSERT INTO users (username, password) VALUES (?, ?)"
    cur.execute(sql, (username, password))
    conn.commit()

def get_user(username):
    # SECURITY: SQL Injection vulnerability - HIGH priority - prevents malicious query execution  
    # Fixed: Use parameterized queries instead of string formatting
    q = "SELECT id, username FROM users WHERE username = ?"
    cur.execute(q, (username,))
    return cur.fetchall()

def run_shell(command):
    # NOTE: Command injection risk if command includes unsanitized input (Issue 4)
    # SECURITY: Command Injection - Not auto-fixable - requires application-specific validation
    return subprocess.getoutput(command)

def deserialize_blob(blob):
    # NOTE: Insecure deserialization of untrusted data (Issue 5)
    # SECURITY: Insecure Deserialization - Not auto-fixable - requires safe serialization format
    return pickle.loads(blob)

if __name__ == "__main__":
    # seed some data
    add_user("alice", "alicepass")
    add_user("bob", "bobpass")

    # Demonstrate risky calls
    print("API_TOKEN in use:", API_TOKEN)
    print(get_user("alice' OR '1'='1"))  # demonstrates SQLi payload
    print(run_shell("echo Hello && whoami"))
    try:
        # attempting to deserialize an arbitrary blob (will likely raise)
        deserialize_blob(b"not-a-valid-pickle")
    except Exception as e:
        print("Deserialization error:", e)