# AgriTrade

AgriTrade is a farmer-to-buyer grain marketplace and an academic database management systems (DBMS) prototype. It connects farm and harvest records to grain listings, quality measurements, buyer orders, simulated payments, and delivery records. Prices are displayed in Indian rupees (INR) per quintal (qtl). One quintal equals 100 kg.

## Features

| Role | What you can do |
| --- | --- |
| Visitor | Browse grain lots, view farm and quality details, and filter by crop, district, grade, maximum moisture, or maximum price. Sort by newest, price, or available quantity. |
| Farmer | Register farms, record harvests, add or edit grain listings and quality measurements, and view orders for your lots. |
| Buyer | View inventory and pricing, place an order for a single grain lot, track your orders, cancel eligible orders, and confirm receipt. |
| Administrator | View marketplace totals, registered users, grain listings, and crop-level reports on quantity, average unit price, and gross value. |

## Stack

- **Application** — Python 3 and Flask, with session-based authentication, Werkzeug password hashing, and CSRF tokens on POST requests.
- **Database** — MySQL 8.0 with InnoDB, accessed through MySQL Connector/Python and parameterized SQL. Flask reuses a database connection within each request.
- **Interface** — Server-rendered Jinja templates, HTML, CSS, and vanilla JavaScript.
- **Configuration** — `python-dotenv` loads local settings from `.env`.

## Run locally

Install Python 3, start MySQL 8.0, and make sure the `mysql` command-line client is on your PATH. Run the following commands in PowerShell from the folder containing `app.py`. In the supplied workspace, that is the `agritrade/` folder.

### 1. Install dependencies and configure Flask

```powershell
python -m venv venv
.\venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
.\venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"
```

Copy `.env.example` only when creating a new `.env`. Set your MySQL credentials and use the generated value for `SECRET_KEY`.

| Variable | Local setting |
| --- | --- |
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_USER` | MySQL account with access to `agritrade_db` |
| `DB_PASSWORD` | Password for that account |
| `DB_NAME` | `agritrade_db`, the database selected by the SQL scripts |
| `SECRET_KEY` | Random secret used to sign Flask sessions |

### 2. Create the database

Use a MySQL account with permission to create the database and its tables. Replace `root` in the commands if you use a different setup account.

**Run the schema and sample import only against a disposable local database.** The schema drops and recreates all ten project tables. The sample import truncates them before inserting fictional records.

```powershell
mysql -u root -p --execute="source schema.sql"
```

### 3. Load the fictional demo data

The bundled `seed.sql` uses an older harvest column name and includes two obsolete columns on listing inserts. This command adapts the SQL in memory before piping it to MySQL. The demo data also supplies the crop catalog used by the farmer forms.

```powershell
& {
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $seed = Get-Content -LiteralPath seed.sql -Raw -Encoding UTF8
    $seed = $seed.Replace(
        'harvest_date, quantity) VALUES',
        'harvest_date, quantity_harvested_qtl) VALUES'
    )
    $seed = $seed.Replace(
        'listing_id, farmer_id, farm_id, harvest_id, crop_id, title',
        'listing_id, farmer_id, harvest_id, title'
    )
    $seed = $seed -replace "(?m)^(\(\d+,\s*\d+,\s*)\d+,\s*(\d+,\s*)\d+,\s*(?=')", '$1$2'
    $seed | mysql -u root -p --default-character-set=utf8mb4 agritrade_db
}
```

### 4. Start Flask

```powershell
.\venv\Scripts\python.exe -m flask --app app run
```

Open [AgriTrade](http://127.0.0.1:5000/) and check [System Diagnostics](http://127.0.0.1:5000/health). A connected database should display `CONNECTED`.

## Demo accounts

The fictional accounts below share the password `Demo@1234`. The seed data already includes matching password hashes.

| Role | Email | Start page after sign-in |
| --- | --- | --- |
| Farmer | `farmer1@example.com` | `/farmer/dashboard` |
| Buyer | `buyer1@example.com` | `/buyer/dashboard` |
| Administrator | `admin1@example.com` | `/admin` |

1. Sign in as the farmer and open **My Listings**. Inspect an existing lot or publish a lot using a farm, harvest details, asking price, available quantity, and grain quality fields.
2. Sign in as the buyer, browse `/listings`, and order a quantity within a lot's available stock. Open `/orders` to see the order and its simulated payment status.
3. Sign in as the administrator and open `/admin/reports` to see crop-level trading totals.

## Database design

| Tables | Relationship |
| --- | --- |
| `Users`, `Farms` | Each farm belongs to a farmer. Users also represent buyers and administrators. |
| `Crops`, `Harvests` | A harvest links a farm to a crop and records its season, date, and quantity. |
| `Listings`, `Grain_Quality` | A listing links a seller and harvest to available stock and an asking price. Quality records hold grade, moisture, purity, and inspection status. |
| `Orders`, `Order_Items` | An order belongs to a buyer. Order items reference listings and preserve the unit price at purchase. |
| `Payments`, `Deliveries` | Order-linked records store simulated payment status and delivery details such as dispatch and receipt quantities. |

The schema uses primary and foreign keys, indexes, and fixed-precision `DECIMAL` columns for money and quantities. Reporting queries join listings, harvests, crops, and order items to summarize trading activity.

## Project structure

```text
agritrade/
├── app.py                   # Flask routes, sessions, ordering, and reporting
├── db.py                    # Connection lifecycle and SQL helpers
├── routes/listings.py       # Farmer listing pages and forms
├── schema.sql               # MySQL database and table definitions
├── seed.sql                 # Fictional sample records
├── create_seed_users.py     # Resets passwords for sample user IDs 1–11
├── .env.example             # Configuration template
├── requirements.txt         # Python dependencies
├── templates/               # Jinja page templates
├── static/                  # CSS, JavaScript, and uploads directory
└── docs/ui_design_notes.md  # Interface design reference
```

The supplied workspace also includes the project abstract, architecture guide, UI reference screenshots, and `test_agritrade.py` one level above the application.

## Testing and diagnostics

- `/crops` displays the crop catalog. Use `/crops?format=json` for JSON.
- `/health?format=json` returns HTTP 200 for a connected database and HTTP 503 when the database check fails.
- To run the included smoke tests from the supplied workspace root, use the command below after setup. The tests exercise page rendering, demo logins, marketplace listings, and registration. Use a disposable seeded database. The registration test writes a fixed email address and can fail on a repeat run if that account already exists.

```powershell
.\agritrade\venv\Scripts\python.exe -B -m unittest -v test_agritrade
```

## Prototype limits

- Database failures can trigger built-in sample listings and demo sign-ins. Registrations in that mode are held in memory and disappear on restart. Persistent writes require MySQL.
- On case-sensitive MySQL installations, use an instance initialized with `lower_case_table_names=1`. The SQL scripts use mixed-case table names, while the Python queries use lowercase names.
- Payment and refund records are simulated. Confirming receipt updates the order status. Delivery rows are supplied by the seed data, and the app has no separate dispatch or weighbridge workflow.
- The listing photo field provides a browser preview only. Order placement, cancellation, and listing creation each make multiple separately committed writes, so concurrent requests or a partial failure can leave related records out of sync.
