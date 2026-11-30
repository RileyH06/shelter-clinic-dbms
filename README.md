# shelter-clinic-dbms
Group 10 project
## authors
Riley Herritt, Kelsey Wright

## Run the JavaFX frontend with a local MySQL database

You need a JDK, Maven, and a running MySQL server. The app connects to `localhost:3306` and uses the `shelterclinic_schema` database. On a Mac, you can get Maven (and Java with it) through Homebrew: `brew install maven`.

### 1. Create the database

In MySQL Workbench, connect to `localhost` on port `3306` using an existing MySQL account. Run this first:

```sql
CREATE DATABASE IF NOT EXISTS shelterclinic_schema;
```

Then open and run these files **in this order**:

| Order | File | What it does |
|---|---|---|
| 1 | [shelterclinic_schema.sql](shelterclinic_schema.sql) | Creates all 7 tables |
| 2 | [capacity-trigger.sql](capacity-trigger.sql) | Adds the trigger that rejects admissions when the shelter is full |
| 3 | [sample-data.sql](sample-data.sql) | Loads the shelter, 10 users, 10 animals, tags and medical records, then shows row counts |
| 4 | [queries.sql](queries.sql) | Business queries (Q1–Q7), INSERT/UPDATE/DELETE with before and after, and statements that are supposed to fail. Run these one at a time. |

**To reset the database** (for example, before the demo), run this, then files 1–3 again:

```sql
DROP DATABASE IF EXISTS shelterclinic_schema;
CREATE DATABASE shelterclinic_schema;
```

### 2. Set your MySQL login

The app reads your MySQL username and password from the `DB_USER` and `DB_PASSWORD` environment variables, so no password is stored in the code. Set them in the same terminal you start the app from. They only last for that terminal session.

**Windows (PowerShell)**, at the repository root:

```powershell
$env:DB_USER = "your_mysql_username"
$dbPassword = Read-Host "MySQL password" -AsSecureString
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new("", $dbPassword).Password
```

**Mac (zsh)**, at the repository root:

```bash
export DB_USER=your_mysql_username
read -s "DB_PASSWORD?MySQL password: "; export DB_PASSWORD; echo
```

### 3. Start the app

In the same terminal:

```bash
cd shelterclinic
mvn javafx:run
```

Look for `Connected to MySQL: shelterclinic_schema` in the terminal.

### Sample logins (from sample-data.sql)

| Role | Login | Password |
|---|---|---|
| Shelter | Shelter ID `482913` | `Shelter#Login2026` |
| User | `jordan.miller@gmail.com` | `Jordan#Pets2026` |

The other 9 user logins are in `sample-data.sql`.
