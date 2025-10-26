# Final Project Structure

**Status:** ✅ All decisions made - This is the structure we'll implement!

---

## 📁 Complete Folder Structure

```
finance-webapp/
│
├── README.md                         # 📖 Main project documentation (GitHub displays this)
├── .gitignore                        # Git ignore rules
├── .env.example                      # 📋 Environment variables template (committed)
├── .env                              # 🔒 Actual environment variables (git-ignored)
├── docker-compose.yml                # 🐳 Container orchestration
├── Makefile                          # 🛠️ Command shortcuts
├── LICENSE                           # License file
│
├── docs/                             # 📚 Planning and architecture documents
│   ├── ARCHITECTURE.md               # Complete architecture decisions
│   ├── DECISIONS.md                  # Quick decisions summary
│   ├── FOLDER_STRUCTURE_DESIGN.md    # Folder structure options (this design doc)
│   ├── PROJECT_STRUCTURE.md          # Original structure reference
│   └── START_HERE.md                 # Getting started guide
│
├── backend/                          # 🐍 Python FastAPI Application
│   ├── Dockerfile                    # Backend container definition
│   ├── requirements.txt              # Python dependencies
│   ├── .python-version               # Python version for pyenv (3.11)
│   ├── alembic.ini                   # Alembic configuration
│   │
│   ├── app/                          # Main application code
│   │   ├── __init__.py
│   │   ├── main.py                   # FastAPI app entry point, CORS setup
│   │   ├── config.py                 # Configuration (DB URL, settings)
│   │   ├── database.py               # Database connection and session
│   │   │
│   │   ├── models/                   # 🗃️ SQLAlchemy ORM Models
│   │   │   ├── __init__.py
│   │   │   ├── user.py               # User model (id, email, password_hash)
│   │   │   ├── asset.py              # Asset model (symbol, type, quantity, etc.)
│   │   │   └── asset_price.py        # AssetPrice model (symbol, price, timestamp)
│   │   │
│   │   ├── schemas/                  # 📋 Pydantic Schemas (Request/Response)
│   │   │   ├── __init__.py
│   │   │   ├── asset.py              # AssetCreate, AssetUpdate, AssetResponse
│   │   │   └── portfolio.py          # PortfolioSummary, PortfolioStats
│   │   │
│   │   ├── api/                      # 🌐 API Endpoints (Routes)
│   │   │   ├── __init__.py
│   │   │   ├── assets.py             # CRUD endpoints for assets
│   │   │   ├── prices.py             # Price update endpoint
│   │   │   └── portfolio.py          # Portfolio summary endpoint
│   │   │
│   │   └── services/                 # 💼 Business Logic
│   │       ├── __init__.py
│   │       ├── yahoo_finance.py      # Yahoo Finance API integration
│   │       └── portfolio.py          # Portfolio calculations (gains, totals)
│   │
│   ├── alembic/                      # 🔄 Database Migrations
│   │   ├── versions/                 # Migration files (auto-generated)
│   │   │   └── .gitkeep
│   │   ├── env.py                    # Alembic environment config
│   │   └── script.py.mako            # Migration template
│   │
│   └── tests/                        # 🧪 Backend Tests (mirrors app/ structure)
│       ├── __init__.py
│       ├── conftest.py               # Pytest fixtures
│       ├── models/                   # Model tests
│       │   ├── __init__.py
│       │   ├── test_user.py
│       │   ├── test_asset.py
│       │   └── test_asset_price.py
│       ├── api/                      # API endpoint tests
│       │   ├── __init__.py
│       │   ├── test_assets.py
│       │   ├── test_prices.py
│       │   └── test_portfolio.py
│       └── services/                 # Service tests
│           ├── __init__.py
│           ├── test_yahoo_finance.py
│           └── test_portfolio.py
│
├── frontend/                         # ⚛️ React Application
│   ├── Dockerfile                    # Frontend container definition
│   ├── package.json                  # Node dependencies
│   ├── package-lock.json             # Locked dependencies
│   ├── vite.config.js                # Vite configuration
│   ├── .eslintrc.json                # ESLint configuration (optional)
│   ├── index.html                    # HTML entry point
│   │
│   ├── public/                       # Static assets
│   │   └── favicon.ico
│   │
│   └── src/                          # React source code
│       ├── main.jsx                  # React app entry point (renders App)
│       ├── App.jsx                   # Main App component (composes everything)
│       │
│       ├── components/               # 🧩 React Components
│       │   ├── PortfolioSummary.jsx  # Displays total value, gains/losses
│       │   ├── AssetList.jsx         # Table of all assets
│       │   ├── AssetForm.jsx         # Form to add/edit assets
│       │   └── UpdatePricesButton.jsx # Button to refresh prices from API
│       │
│       ├── services/                 # 🔌 API Service Functions
│       │   └── api.js                # Functions to call backend (fetchAssets, etc.)
│       │
│       └── styles/                   # 🎨 CSS Stylesheets
│           └── App.css               # Main application styles
│
├── scripts/                          # 🔧 Helper Scripts
│   ├── backup.sh                     # Database backup script
│   ├── restore.sh                    # Database restore script
│   └── setup_env.sh                  # Environment setup helper (optional)
│
└── backups/                          # 💾 Database Backups (git-ignored)
    ├── .gitkeep                      # Keep folder in git (but not backups)
    └── finance_YYYYMMDD_HHMMSS.sql   # Timestamped SQL backups (git-ignored)
```

---

## 🗂️ Key Files Explained

### Root Level

| File | Purpose |
|------|---------|
| `README.md` | Main project documentation (visible on GitHub) |
| `.gitignore` | Excludes venv/, node_modules/, backups/, .env, etc. |
| `.env.example` | Template showing required environment variables (committed) |
| `.env` | Actual secrets and config values (git-ignored) |
| `docker-compose.yml` | Defines 3 services: db, backend, frontend |
| `Makefile` | Command shortcuts (make dev, make backup, etc.) |
| `LICENSE` | MIT license |

### Backend Structure

#### `app/` Main Application
- **`main.py`**: FastAPI app initialization, CORS, route mounting
- **`config.py`**: Settings class with environment variables
- **`database.py`**: SQLAlchemy engine, session factory

#### `app/models/` Database Models
- **`user.py`**: User table (single user for MVP)
- **`asset.py`**: Asset table (portfolio items)
- **`asset_price.py`**: AssetPrice table (price history)

#### `app/schemas/` Pydantic Schemas
- **`asset.py`**: Request/response schemas for assets
- **`portfolio.py`**: Portfolio summary schemas

#### `app/api/` API Endpoints
- **`assets.py`**: GET, POST, PUT, DELETE /api/assets
- **`prices.py`**: POST /api/prices/update
- **`portfolio.py`**: GET /api/portfolio/summary

#### `app/services/` Business Logic
- **`yahoo_finance.py`**: Fetch prices from Yahoo Finance API
- **`portfolio.py`**: Calculate portfolio value, gains, losses

#### `alembic/` Database Migrations
- **`versions/`**: Auto-generated migration files
- **`env.py`**: Alembic environment configuration

#### `tests/` Test Suite (mirrors app/ structure)
- **Mirrors `app/` folder structure** for easy navigation
- **No `test_` prefix on folders** - just models/, api/, services/
- **`test_` prefix only on files** - test_asset.py, test_assets.py, etc.

### Frontend Structure

#### `src/` Source Code
- **`main.jsx`**: Entry point, renders App component
- **`App.jsx`**: Main component that composes everything

#### `src/components/` UI Components
- **`PortfolioSummary.jsx`**: Shows total value, cost, gain/loss
- **`AssetList.jsx`**: Table displaying all assets
- **`AssetForm.jsx`**: Form to add or edit an asset
- **`UpdatePricesButton.jsx`**: Button to trigger price refresh

#### `src/services/` API Layer
- **`api.js`**: Functions like fetchAssets(), createAsset(), updatePrices()

#### `src/styles/` Stylesheets
- **`App.css`**: Main application styling

### Scripts

| Script | Purpose |
|--------|---------|
| `backup.sh` | Creates timestamped SQL dump of database |
| `restore.sh` | Restores database from a backup file |
| `setup_env.sh` | Helper to copy .env.example to .env (optional) |

---

## 🔧 Makefile Commands

The Makefile at root provides these commands:

### Setup & Installation
```bash
make setup          # Install pyenv, Python 3.11, venv, dependencies
make docker-build   # Build all Docker images
make install-backend   # Install backend dependencies only
make install-frontend  # Install frontend dependencies only
```

### Development
```bash
make dev            # Start all services (db + backend + frontend)
make dev-backend    # Start backend only
make dev-frontend   # Start frontend only
make stop           # Stop all services
```

### Database
```bash
make db-create      # Create and start PostgreSQL container
make db-start       # Start existing PostgreSQL container
make db-stop        # Stop PostgreSQL container
make db-restart     # Restart PostgreSQL container
make db-shell       # Open psql interactive shell
make db-logs        # View database logs
make migrate        # Run all pending migrations
make migrate-auto   # Auto-generate migration from model changes
make migrate-create # Create empty migration file
```

### Backup & Restore
```bash
make backup         # Create timestamped SQL backup in backups/
make restore        # Restore from latest backup (or specify file)
make list-backups   # List all available backups
```

### Testing & Quality
```bash
make test           # Run all backend tests
make test-backend   # Run backend tests only
make test-frontend  # Run frontend tests (when added)
make lint           # Run linters (ruff, black)
make format         # Auto-format code
```

### Utilities
```bash
make logs           # View logs from all containers
make logs-backend   # View backend logs only
make logs-frontend  # View frontend logs only
make clean          # Stop containers, remove volumes, clean cache
make reset          # Nuclear option: clean + remove all data
make help           # Show all available commands with descriptions
```

---

## 🌐 Port Mappings

| Service | Container Port | Host Port | URL |
|---------|----------------|-----------|-----|
| PostgreSQL | 5432 | 5432 | `localhost:5432` |
| Backend (FastAPI) | 8000 | 8000 | http://localhost:8000 |
| Backend Docs | 8000 | 8000 | http://localhost:8000/docs |
| Frontend (React) | 3000 | 3000 | http://localhost:3000 |

---

## 🔐 Environment Variables (.env)

Example `.env.example` template:

```bash
# Database Configuration
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=finance_db
DATABASE_URL=postgresql://postgres:postgres@db:5432/finance_db

# Backend Configuration
BACKEND_HOST=0.0.0.0
BACKEND_PORT=8000
BACKEND_CORS_ORIGINS=http://localhost:3000,http://localhost:5173

# Frontend Configuration
VITE_API_URL=http://localhost:8000

# Development Settings
ENVIRONMENT=development
DEBUG=true
LOG_LEVEL=info
```

Users copy `.env.example` to `.env` and customize as needed.

---

## 📝 .gitignore Strategy

Key things to ignore:

```gitignore
# Python
__pycache__/
*.py[cod]
*$py.class
venv/
.python-version

# Node
node_modules/
dist/
.vite/

# Environment
.env
*.local

# Database
*.db
*.sqlite

# Backups
backups/*.sql

# IDEs
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db

# Logs
*.log
```

---

## 🧪 Test Structure Explanation

The `tests/` folder **mirrors** the `app/` structure:

```
app/
├── models/
│   ├── user.py
│   ├── asset.py
│   └── asset_price.py
├── api/
│   ├── assets.py
│   ├── prices.py
│   └── portfolio.py
└── services/
    ├── yahoo_finance.py
    └── portfolio.py

tests/                          # 👈 Same structure!
├── models/
│   ├── test_user.py            # Tests for user.py
│   ├── test_asset.py           # Tests for asset.py
│   └── test_asset_price.py     # Tests for asset_price.py
├── api/
│   ├── test_assets.py          # Tests for assets.py
│   ├── test_prices.py          # Tests for prices.py
│   └── test_portfolio.py       # Tests for portfolio.py
└── services/
    ├── test_yahoo_finance.py   # Tests for yahoo_finance.py
    └── test_portfolio.py       # Tests for portfolio.py
```

**Benefits:**
- Easy to find tests for any module
- Clear 1-to-1 mapping
- Scalable as app grows

---

## 🚀 Development Workflow

### First Time Setup
```bash
git clone <repo>
cd finance-webapp
make setup              # Install everything
make docker-build       # Build containers
cp .env.example .env    # Create environment file
make db-create          # Setup database
make migrate            # Run migrations
make dev                # Start app! 🎉
```

### Daily Development
```bash
make dev                # Start all services
# Edit code...
# Changes hot-reload automatically
make logs               # Check for errors
# Ctrl+C to stop
```

### Before Major Changes
```bash
make backup             # Save current state
# Make your changes...
# If something breaks:
make restore            # Restore from backup
```

---

## ✅ Structure Decisions Summary

| Aspect | Choice | Rationale |
|--------|--------|-----------|
| **Backend** | Modular by feature | Clean, scalable, professional |
| **Frontend** | Organized by type | Standard React pattern |
| **Config** | Root level | Industry standard, easy to find |
| **Docs** | README at root, rest in docs/ | Clean root, organized planning docs |
| **Scripts** | scripts/ folder | Organized, standard practice |
| **Backups** | backups/ folder (git-ignored) | Convenient for development |
| **Tests** | Separate tests/ (mirrors app/) | Clean separation, easy navigation |
| **Env** | .env.example + .env | Best practice, documents requirements |

---

## 📦 Dependencies Preview

### Backend (requirements.txt)
```
fastapi==0.104.1
uvicorn[standard]==0.24.0
sqlalchemy==2.0.23
alembic==1.12.1
psycopg2-binary==2.9.9
pydantic==2.5.0
pydantic-settings==2.1.0
yfinance==0.2.32
python-dotenv==1.0.0
```

### Frontend (package.json)
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.2.0",
    "vite": "^5.0.0"
  }
}
```

---

## 🎯 Next Steps

**Status:** ✅ Structure finalized - Ready to implement!

1. Create all folders and basic files
2. Set up Makefile with all commands
3. Create docker-compose.yml
4. Initialize backend with FastAPI
5. Initialize frontend with Vite + React
6. Set up database and Alembic
7. Start building features!

---

**Document Version:** 1.0 - Final Structure  
**Date:** October 25, 2025  
**Status:** ✅ Ready for implementation

