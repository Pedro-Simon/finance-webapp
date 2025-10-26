# Project Structure

This document shows the complete folder and file organization for the finance web app.

```
finance-webapp/
├── Makefile                          # 🛠️ All helper commands (make setup, make dev, etc.)
├── README.md                         # Project documentation
├── .gitignore                        # Git ignore rules
├── docker-compose.yml                # 🐳 Container orchestration
│
├── backend/                          # 🐍 Python FastAPI application
│   ├── Dockerfile                    # Backend container definition
│   ├── requirements.txt              # Python dependencies
│   ├── .python-version               # Python version (managed by pyenv)
│   │
│   ├── app/                          # Main application code
│   │   ├── __init__.py
│   │   ├── main.py                   # FastAPI app entry point
│   │   ├── config.py                 # Configuration (database URL, etc.)
│   │   │
│   │   ├── models/                   # 🗃️ SQLAlchemy ORM models
│   │   │   ├── __init__.py
│   │   │   ├── user.py               # User model
│   │   │   ├── asset.py              # Asset model
│   │   │   └── asset_price.py        # AssetPrice model
│   │   │
│   │   ├── schemas/                  # 📋 Pydantic schemas (request/response)
│   │   │   ├── __init__.py
│   │   │   ├── asset.py              # Asset schemas (AssetCreate, AssetResponse)
│   │   │   └── portfolio.py          # Portfolio schemas (PortfolioSummary)
│   │   │
│   │   ├── api/                      # 🌐 API endpoints (routes)
│   │   │   ├── __init__.py
│   │   │   ├── assets.py             # Asset CRUD endpoints
│   │   │   ├── prices.py             # Price update endpoints
│   │   │   └── portfolio.py          # Portfolio summary endpoint
│   │   │
│   │   ├── services/                 # 💼 Business logic
│   │   │   ├── __init__.py
│   │   │   ├── yahoo_finance.py      # Yahoo Finance API integration
│   │   │   └── portfolio.py          # Portfolio calculations
│   │   │
│   │   └── database.py               # Database connection setup
│   │
│   └── alembic/                      # 🔄 Database migrations
│       ├── versions/                 # Migration files
│       ├── env.py
│       └── alembic.ini
│
├── frontend/                         # ⚛️ React application
│   ├── Dockerfile                    # Frontend container definition
│   ├── package.json                  # Node dependencies
│   ├── vite.config.js                # Vite configuration
│   ├── index.html                    # HTML entry point
│   │
│   └── src/                          # React source code
│       ├── main.jsx                  # React app entry point
│       ├── App.jsx                   # Main App component
│       │
│       ├── components/               # React components
│       │   ├── PortfolioSummary.jsx  # Shows total value, gains/losses
│       │   ├── AssetList.jsx         # Table of all assets
│       │   ├── AssetForm.jsx         # Form to add/edit assets
│       │   └── UpdatePricesButton.jsx # Button to refresh prices
│       │
│       ├── services/                 # API service functions
│       │   └── api.js                # Functions to call backend API
│       │
│       └── styles/                   # CSS files
│           └── App.css               # Main styling
│
├── scripts/                          # 🔧 Helper scripts
│   ├── backup.sh                     # Database backup script
│   └── restore.sh                    # Database restore script
│
├── backups/                          # 💾 Database backups (git-ignored)
│   └── .gitkeep
│
└── docs/                             # 📚 Documentation
    ├── ARCHITECTURE.md               # Architecture decisions document
    ├── DECISIONS.md                  # Quick decisions summary
    └── API.md                        # API documentation (to be created)
```

---

## 🛠️ Makefile Commands

The `Makefile` at the root provides easy commands:

```bash
# Setup & Installation
make setup              # Install pyenv, Python, dependencies
make docker-build       # Build all Docker images

# Development
make dev                # Start all services (db + backend + frontend)
make dev-backend        # Start backend only
make dev-frontend       # Start frontend only

# Database
make db-create          # Create and start PostgreSQL
make db-start           # Start PostgreSQL
make db-stop            # Stop PostgreSQL
make db-restart         # Restart PostgreSQL
make db-shell           # Open psql shell
make db-logs            # View database logs
make migrate            # Run Alembic migrations
make migrate-create     # Create new migration

# Backup & Restore
make backup             # Backup database to backups/
make restore            # Restore from latest backup

# Testing & Quality
make test               # Run backend tests
make lint               # Run linters (ruff, black)
make format             # Format code

# Utilities
make logs               # View all container logs
make clean              # Stop containers, clean cache
make help               # Show all commands
```

---

## 📦 Key Files Explained

### Root Level
- **Makefile**: Command shortcuts for common tasks
- **docker-compose.yml**: Defines 3 services (db, backend, frontend)
- **.gitignore**: Excludes venv/, node_modules/, backups/, etc.

### Backend
- **requirements.txt**: fastapi, sqlalchemy, alembic, yfinance, psycopg2
- **app/main.py**: FastAPI app with CORS, routes mounted
- **app/models/**: Database table definitions (User, Asset, AssetPrice)
- **app/schemas/**: Request/response data validation
- **app/api/**: Endpoint handlers (CRUD operations)
- **app/services/**: Business logic (Yahoo Finance calls, calculations)

### Frontend
- **package.json**: react, react-dom, vite
- **src/App.jsx**: Main component that composes everything
- **src/components/**: Reusable UI components
- **src/services/api.js**: Functions like `fetchAssets()`, `updatePrices()`

### Scripts
- **backup.sh**: Creates timestamped SQL dump
- **restore.sh**: Restores database from backup file

---

## 🚀 Development Flow

### First Time Setup
```bash
1. git clone <repo>
2. cd finance-webapp
3. make setup              # Install everything
4. make docker-build       # Build containers
5. make db-create          # Setup database
6. make migrate            # Run migrations
7. make dev                # Start app!
```

### Daily Development
```bash
1. make dev                # Start everything
2. Edit code
3. Changes hot-reload automatically
4. make logs               # Check for errors
5. Ctrl+C to stop
```

### Before Risky Changes
```bash
make backup                # Save current state
# Make your changes...
# If something breaks: make restore
```

---

## 📊 Port Mapping

| Service | Container Port | Host Port | Access URL |
|---------|----------------|-----------|------------|
| PostgreSQL | 5432 | 5432 | `localhost:5432` |
| Backend | 8000 | 8000 | http://localhost:8000 |
| Backend Docs | 8000 | 8000 | http://localhost:8000/docs |
| Frontend | 3000 | 3000 | http://localhost:3000 |

---

## 🔐 Environment Variables

Will be defined in `.env` file (git-ignored):

```bash
# Database
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=finance_db
DATABASE_URL=postgresql://postgres:postgres@db:5432/finance_db

# Backend
BACKEND_CORS_ORIGINS=http://localhost:3000

# Frontend
VITE_API_URL=http://localhost:8000
```

---

## 📝 Notes

- **Git**: Ignore `venv/`, `node_modules/`, `backups/`, `__pycache__/`, `.env`
- **Python Version**: 3.11+ (managed by pyenv)
- **Node Version**: 18+ (for Vite/React)
- **Database**: PostgreSQL 15
- **Hot Reload**: Both backend (uvicorn) and frontend (Vite) support hot reload

---

**Status**: ✅ Structure defined, ready to implement!

