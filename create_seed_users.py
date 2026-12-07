import os
import mysql.connector
from dotenv import load_dotenv
from werkzeug.security import generate_password_hash

# Load environment variables from .env
load_dotenv()

# Get DB credentials
db_config = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD', ''),
    'database': os.getenv('DB_NAME', 'agritrade_db')
}

# Generate password hash for demo password
password_hash = generate_password_hash("Demo@1234")

# Connect to database
conn = mysql.connector.connect(**db_config)
cursor = conn.cursor()

# Update password_hash for all users (1-11)
update_query = "UPDATE users SET password_hash = %s WHERE user_id BETWEEN 1 AND 11"
cursor.execute(update_query, (password_hash,))

# Commit changes
conn.commit()

# Close connection
cursor.close()
conn.close()

print("Password hash updated for all users.")