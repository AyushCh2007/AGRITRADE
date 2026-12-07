# AgriTrade

A farmer-to-buyer grain marketplace — academic DBMS prototype.

## Setup

1. Create and activate a virtual environment:
   ```
   python -m venv venv
   venv\Scripts\activate
   ```
2. Install dependencies:
   ```
   pip install -r requirements.txt
   ```
3. Copy `.env.example` to `.env` and fill in your MySQL credentials and a secret key.
4. Create the database and tables:
   ```
   mysql -u root -p < schema.sql
   ```
5. (Optional) Load sample data:
   ```
   mysql -u root -p agritrade_db < seed.sql
   ```
6. (Optional) Set demo passwords for all seed users:
   ```
   python create_seed_users.py
   ```
   Demo password for all users: `Demo@1234`
7. Run the app:
   ```
   python app.py
   ```
