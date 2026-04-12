# app.py - Sample Python Web Application
# WARNING: This file contains INTENTIONAL vulnerabilities for learning purposes
# These would be caught by our security pipeline

import sqlite3
import subprocess
import os
from flask import Flask, request, jsonify

app = Flask(__name__)

# ============================================================
# VULNERABILITY 1: HARDCODED SECRET (caught by Gitleaks + Semgrep)
# In production, NEVER put secrets directly in code.
# Use AWS Secrets Manager, environment variables, or GitHub Secrets.
# ============================================================
DATABASE_PASSWORD = "SuperSecret123!"        # VULNERABLE - hardcoded password  # gitleaks:allow
AWS_SECRET_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"  # gitleaks:allow
API_TOKEN = "ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"          # gitleaks:allow


# ============================================================
# VULNERABILITY 2: SQL INJECTION (caught by Semgrep)
# The user's input is directly inserted into the SQL query.
# An attacker can type: ' OR '1'='1 to bypass authentication.
# ============================================================
@app.route('/login', methods=['POST'])
def login():
    username = request.form['username']
    password = request.form['password']
    
    conn = sqlite3.connect('users.db')
    cursor = conn.cursor()
    
    # VULNERABLE: Direct string formatting in SQL query
    query = f"SELECT * FROM users WHERE username='{username}' AND password='{password}'"
    cursor.execute(query)  # An attacker can inject SQL here
    
    # SECURE version (commented out - this is what Semgrep would suggest):
    # cursor.execute("SELECT * FROM users WHERE username=? AND password=?", (username, password))
    
    user = cursor.fetchone()
    return jsonify({"logged_in": user is not None})


# ============================================================
# VULNERABILITY 3: COMMAND INJECTION (caught by Semgrep)
# The user's input is passed directly to a shell command.
# An attacker can type: "google.com; rm -rf /" 
# ============================================================
@app.route('/ping', methods=['GET'])
def ping():
    host = request.args.get('host')
    
    # VULNERABLE: User input directly in shell command
    result = subprocess.run(f"ping {host}", shell=True, capture_output=True)
    
    # SECURE version:
    # result = subprocess.run(["ping", "-c", "1", host], capture_output=True)
    
    return result.stdout.decode()


# ============================================================
# SAFE ENDPOINT (to show contrast with vulnerable ones)
# ============================================================
@app.route('/health', methods=['GET'])
def health():
    return jsonify({"status": "healthy", "version": "1.0.0"})


# NEW ENDPOINT - added by a developer who didn't think about security
@app.route('/user', methods=['GET'])
def get_user():
    """Get user by ID - VULNERABLE to SQL injection"""
    user_id = request.args.get('id')
    
    conn = sqlite3.connect('users.db')
    cursor = conn.cursor()
    
    # VULNERABLE: Another SQL injection
    # An attacker can call: /user?id=1 OR 1=1
    query = "SELECT * FROM users WHERE id=" + user_id
    cursor.execute(query)
    
    # NEW SECRET - will be caught by Gitleaks
    INTERNAL_API_KEY = "sk-prod-xxxx-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"  
    
    user = cursor.fetchone()
    return jsonify({"user": user})


if __name__ == '__main__':
    # VULNERABLE: debug=True exposes stack traces and the Werkzeug debugger in production
    app.run(debug=True, host='0.0.0.0', port=5000)