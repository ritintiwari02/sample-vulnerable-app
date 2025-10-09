# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
import sqlite3
import subprocess
import pickle
import os

# FIXED: API token now loaded from environment variable (Issue 1 - Credentials Exposure)
# Set API_TOKEN environment variable before running: export API_TOKEN="your-secure-token"
API_TOKEN = os.getenv('API_TOKEN', 'PLACEHOLDER_TOKEN_SET_ENV_VAR')

# FIXED: Database moved to secure application data directory (Issue 2 - Insecure Data Storage)
# Create secure data directory with proper permissions
DATA_DIR = os.path.expanduser('~/.local/share/sample-app')
os.makedirs(DATA_DIR, mode=0o700, exist_ok=True)  # Only owner can read/write/execute
DB_PATH = os.path.join(DATA_DIR, 'app_users.db')

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
conn.commit()

def add_user(username, password):
    # FIXED: SQL injection vulnerability fixed with parameterized queries (Issue 3)
    # Using ? placeholders instead of string formatting prevents SQL injection
    sql = "INSERT INTO users (username, password) VALUES (?, ?)"
    cur.execute(sql, (username, password))
    conn.commit()

def get_user(username):
    # FIXED: SQL injection vulnerability fixed with parameterized queries (Issue 3)
    # Using ? placeholder instead of string formatting prevents SQL injection
    q = "SELECT id, username FROM users WHERE username = ?"
    cur.execute(q, (username,))
    return cur.fetchall()

def run_shell(command):
    # WARNING: Command injection risk if command includes unsanitized input (Issue 4)
    # TODO: Replace with subprocess.run() with shell=False and validate inputs
    # This function should be reviewed and replaced with secure alternatives
    return subprocess.getoutput(command)

def deserialize_blob(blob):
    # WARNING: Insecure deserialization of untrusted data (Issue 5)
    # TODO: Replace pickle with JSON or other secure serialization format
    # This function should be reviewed and replaced with secure alternatives
    return pickle.loads(blob)

if __name__ == "__main__":
    # Check if API token is properly configured
    if API_TOKEN == 'PLACEHOLDER_TOKEN_SET_ENV_VAR':
        print("WARNING: API_TOKEN environment variable not set. Please configure it for production use.")
    
    # seed some data
    add_user("alice", "alicepass")
    add_user("bob", "bobpass")

    # Demonstrate fixed and remaining risks
    print("API_TOKEN in use:", API_TOKEN if API_TOKEN != 'PLACEHOLDER_TOKEN_SET_ENV_VAR' else '[NOT CONFIGURED]')
    
    # This now safely queries the database without SQL injection risk
    print("Safe user query:", get_user("alice"))
    
    # WARNING: These calls still demonstrate security risks that need manual review
    print("UNSAFE - Command execution:", run_shell("echo Hello && whoami"))
    try:
        # attempting to deserialize an arbitrary blob (will likely raise)
        deserialize_blob(b"not-a-valid-pickle")
    except Exception as e:
        print("Deserialization error:", e)
        print("Deserialization error:", e)