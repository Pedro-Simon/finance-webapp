# Finance Management Web App - Architecture Document

## 📋 Project Overview

A personal investment portfolio management application to track and value your assets (stocks, "renda fixa", papers, crypto) with real-time price updates from market data.

---

## 🏗️ Proposed Architecture

### High-Level Architecture
```
┌─────────────────┐         ┌──────────────────┐         ┌─────────────────┐
│                 │         │                  │         │                 │
│    Frontend     │◄───────►│   Backend API    │◄───────►│   PostgreSQL    │
│   (Container)   │   HTTP  │   (Container)    │   SQL   │   (Container)   │
│                 │         │                  │         │                 │
└─────────────────┘         └──────────────────┘         └─────────────────┘
                                      │
                                      │ HTTP
                                      ▼
                            ┌──────────────────┐
                            │  Yahoo Finance   │
                            │      API         │
                            └──────────────────┘
```

---

## 🛠️ Technology Stack

### ✅ Backend (Defined)
- **Language:** Python 3.11+
- **Web Framework:** FastAPI (modern, async, auto-documentation)
- **ORM:** SQLAlchemy 2.0
- **Migrations:** Alembic
- **Database:** PostgreSQL 15
- **Finance API:** yfinance (Yahoo Finance Python library)
- **Validation:** Pydantic (built-in with FastAPI)

### ✅ Frontend (Defined - Simple React Approach)
- **Framework:** React 18 + Vite
- **Styling:** Plain CSS (or Tailwind CSS for simplicity)
- **State Management:** React useState only (no Redux/Context yet)
- **HTTP Client:** fetch API (built-in, no axios needed initially)
- **Build Tool:** Vite (fast, minimal config)

**Simple React Strategy:**
- Start with functional components only
- Use basic hooks: `useState` for state, `useEffect` for data fetching
- No complex routing initially (single page view)
- No external UI libraries (MUI, Ant Design) - learn basics first
- Plain forms with controlled components
- Keep components small and focused

**Initial Component Structure:**
```
src/
  App.jsx                 # Main app component
  components/
    PortfolioSummary.jsx  # Shows total value, gains/losses
    AssetList.jsx         # Table of all assets
    AssetForm.jsx         # Form to add/edit assets
    UpdatePricesButton.jsx # Button to refresh prices
  styles/
    App.css               # Simple styling
```

### 🐳 Infrastructure
- **Containerization:** Docker + Docker Compose
- **Python Version Management:** pyenv
- **Task Runner:** Makefile (simplifies common commands)
- **Local Development:** `make setup`, `make dev`
- **Future Deployment:** AWS (ECS, EC2, or App Runner)

---

## 📊 Database Schema (Simplified)

### Core Tables
```
users
  - id (PK)
  - email
  - password_hash
  - created_at

assets
  - id (PK)
  - user_id (FK)
  - symbol (string) # e.g., "AAPL", "PETR4.SA", "BTC-USD"
  - asset_type (enum) # stocks, renda_fixa, crypto, papers
  - quantity (decimal)
  - purchase_price (decimal)
  - purchase_date (date)
  - notes (text, optional)

asset_prices
  - id (PK)
  - symbol (string)
  - price (decimal)
  - currency (string)
  - updated_at (timestamp)
```

### Key Relationships
- One user has many assets
- Assets reference current prices via symbol lookup
- Price history maintained for trend analysis

---

## 🔄 Key Features & Flow

### 1. Asset Management
- **Add Asset:** User inputs symbol, type, quantity, purchase price, date
- **Edit Asset:** Update quantity or purchase details
- **Remove Asset:** Delete from portfolio
- Backend validates and stores in PostgreSQL

### 2. Portfolio Valuation
- Display all assets with current prices
- Calculate total portfolio value (current price × quantity)
- Show profit/loss per asset (current value - cost basis)
- Show overall portfolio performance

### 3. Price Updates
- **Manual Update:** User clicks "Update Prices" button in frontend
- Frontend calls backend `/api/prices/update`
- Backend fetches latest prices from Yahoo Finance API
- Updates `asset_prices` table with timestamp
- Returns refreshed portfolio with updated valuations

### 4. Portfolio Dashboard
- Summary view: total value, total cost, total gain/loss
- Asset breakdown by type (stocks, crypto, renda fixa, papers)
- List view with sortable columns (symbol, quantity, value, gain/loss)

---

## 🐋 Docker Setup

### Services (docker-compose.yml)
```yaml
services:
  db:
    - PostgreSQL container
    - Persistent volume for data
  
  backend:
    - Python FastAPI app
    - Depends on db
    - Port 8000
  
  frontend:
    - Static file server or Node.js dev server
    - Depends on backend
    - Port 3000
```

### 💾 Docker Backup Strategy Explained

#### How Docker Volumes Work
When PostgreSQL runs in a container, its data needs to persist even when the container stops/restarts. Docker **named volumes** solve this:

```yaml
# In docker-compose.yml
services:
  db:
    image: postgres:15
    volumes:
      - postgres_data:/var/lib/postgresql/data  # Named volume
    
volumes:
  postgres_data:  # Creates persistent storage outside container
```

**What happens:**
- Docker creates a special directory on your host machine (usually in `/var/lib/docker/volumes/`)
- PostgreSQL writes data to `/var/lib/postgresql/data` inside the container
- This data actually lives in the volume on your host
- If container dies, data survives because it's in the volume
- New containers can mount the same volume and see all the data

#### Two-Layer Backup Approach

**Layer 1: Docker Volume Backups (Fast Recovery)**
```bash
# Backup the entire volume (binary copy)
docker run --rm \
  -v postgres_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/postgres-volume-$(date +%Y%m%d).tar.gz /data

# Restore from volume backup
docker run --rm \
  -v postgres_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar xzf /backup/postgres-volume-20251025.tar.gz -C /
```
**Pros:** Fast, exact copy of everything  
**Cons:** Only works with Docker, can't inspect data easily

**Layer 2: SQL Dumps (Portable, Inspectable)**
```bash
# Backup database to SQL file
docker-compose exec -T db pg_dump -U postgres finance_db > backups/finance-$(date +%Y%m%d).sql

# Restore from SQL dump
docker-compose exec -T db psql -U postgres finance_db < backups/finance-20251025.sql
```
**Pros:** Human-readable, works anywhere, version control friendly  
**Cons:** Slower for large databases

#### Recommended Backup Schedule
```
Local Development:
- SQL dumps: Before major changes (manual)
- Volume backups: Weekly (can be automated)

Production:
- SQL dumps: Daily (automated via cron/scheduler)
- Volume backups: Weekly
- Store offsite: AWS S3, Google Drive, etc.
```

#### Simple Backup Script
We'll create a `scripts/backup.sh`:
```bash
#!/bin/bash
# Creates timestamped SQL dump
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p backups
docker-compose exec -T db pg_dump -U postgres finance_db > backups/finance_${DATE}.sql
echo "Backup created: backups/finance_${DATE}.sql"
```

**Usage:** `./scripts/backup.sh` (run before risky changes!)

---

## 🚀 Development Workflow (Using Makefile)

Instead of remembering long Docker commands, use simple Makefile commands:

### Initial Setup
```bash
make setup          # Install pyenv, Python 3.11, create venv, install dependencies
make docker-build   # Build Docker images
make db-create      # Create and start PostgreSQL container
make migrate        # Run database migrations
```

### Daily Development
```bash
make dev            # Start all services (frontend + backend + db)
make dev-backend    # Start only backend (if frontend not needed)
make dev-frontend   # Start only frontend (if backend already running)
```

### Database Management
```bash
make db-start       # Start PostgreSQL container
make db-stop        # Stop PostgreSQL container
make db-restart     # Restart PostgreSQL container
make db-shell       # Open PostgreSQL shell (psql)
make db-logs        # View database logs
make backup         # Create SQL backup with timestamp
make restore        # Restore from latest backup
```

### Utilities
```bash
make test           # Run backend tests
make lint           # Run linters (ruff, black)
make clean          # Stop all containers, clean cache
make logs           # View all container logs
make help           # Show all available commands
```

### Access Points
- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:8000
- **API Docs:** http://localhost:8000/docs
- **PostgreSQL:** localhost:5432

---

## ✅ Architecture Decisions - ALL COMPLETE!

All key architectural decisions have been made. Ready to start implementation! 🚀

### ✅ ~~1. Frontend Framework Choice~~ - DECIDED: Simple React
   - **Decision:** React 18 + Vite with minimal complexity
   - **Approach:** Start simple (no routing, no Redux, plain CSS)
   - **Learn gradually:** Add complexity only when needed

### ✅ ~~2. Authentication & Security~~ - DECIDED: Single User
   - **Decision:** Start as single-user application (no login required)
   - **Benefits:** Simpler to build and deploy, focus on core features
   - **Future:** Can add authentication when/if needed for multi-user

### ✅ ~~3. Data Backup Strategy~~ - DECIDED: Docker Volumes + SQL Dumps
   - **Decision:** Use Docker named volumes with periodic backup script
   - **Implementation:** See "Docker Backup Strategy" section below
   - **Frequency:** Manual backups initially, automate later

### ✅ ~~4. Price Update Frequency~~ - DECIDED: Manual Updates
   - **Decision:** User clicks "Update Prices" button to fetch latest data
   - **Benefits:** Simple, no background jobs needed, user controls API usage
   - **Future:** Add scheduled updates (daily/hourly) with Celery later

### ✅ ~~5. Currency Support~~ - DECIDED: BRL Only
   - **Decision:** All values stored and displayed in Brazilian Reais (R$)
   - **Benefits:** Simpler calculations, no exchange rate complexity
   - **Future:** Add USD/multi-currency support later if needed

### ✅ ~~6. Asset Symbol Format~~ - DECIDED: Yahoo Finance Standard
   - **Decision:** Store symbols with proper Yahoo Finance suffixes
   - **Format Examples:**
     - Brazilian stocks: `PETR4.SA`, `VALE3.SA`, `ITUB4.SA`
     - US stocks: `AAPL`, `GOOGL`, `MSFT`
     - Crypto: `BTC-USD`, `ETH-USD`
     - ETFs: `BOVA11.SA`, `SMAL11.SA`
   - **User Guidance:** Frontend will include symbol format help text

### ✅ ~~7. Developer Experience~~ - DECIDED: Makefile + pyenv
   - **Decision:** Use Makefile for all common development tasks
   - **Benefits:** Simple commands, no need to remember Docker syntax
   - **Python Management:** pyenv for Python version control
   - **Examples:** `make setup`, `make dev`, `make db-start`, `make backup`
   - **Documentation:** `make help` shows all available commands

**Example Makefile Preview:**
```makefile
help:  ## Show all available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST)

setup:  ## Setup development environment
	pyenv install -s 3.11
	pyenv local 3.11
	python -m venv venv
	./venv/bin/pip install -r backend/requirements.txt

dev:  ## Start all services
	docker-compose up

db-start:  ## Start PostgreSQL
	docker-compose up -d db

backup:  ## Backup database
	docker-compose exec -T db pg_dump -U postgres finance_db > backups/finance_$$(date +%Y%m%d).sql
```

---

## 📝 Next Steps - Implementation Roadmap

### Phase 1: Project Setup
1. **Create project structure** - folders for backend/, frontend/, scripts/
2. **Create Makefile** - All helper commands (setup, dev, db-*, backup, etc.)
3. **Setup pyenv** - Python 3.11 environment
4. **Create Docker configuration** - docker-compose.yml, Dockerfiles
5. **Initialize Git** - .gitignore, initial commit

### Phase 2: Backend Development
1. **FastAPI setup** - Basic app structure, CORS configuration
2. **SQLAlchemy models** - User, Asset, AssetPrice models
3. **Alembic migrations** - Database schema setup
4. **API endpoints (CRUD):**
   - POST /api/assets - Add asset
   - GET /api/assets - List all assets
   - PUT /api/assets/{id} - Update asset
   - DELETE /api/assets/{id} - Delete asset
5. **Yahoo Finance integration:**
   - POST /api/prices/update - Fetch latest prices
   - GET /api/portfolio/summary - Calculate totals and gains/losses
6. **Test with Postman/curl** - Verify all endpoints work

### Phase 3: Frontend Development
1. **Create React app** - Vite setup with basic structure
2. **Build components:**
   - PortfolioSummary.jsx - Display totals
   - AssetList.jsx - Table of assets
   - AssetForm.jsx - Add/edit form
   - UpdatePricesButton.jsx - Refresh prices
3. **Connect to API** - fetch calls to backend
4. **Basic styling** - Clean, simple CSS

### Phase 4: Integration & Testing
1. **Test full workflow** - Add assets → Update prices → View portfolio
2. **Create backup script** - scripts/backup.sh
3. **Test with real data** - Mix of PETR4.SA, AAPL, BTC-USD
4. **Bug fixes and polish**

### Phase 5: Documentation & Deployment Prep
1. **Update README** - How to run the project
2. **Document API** - FastAPI auto-docs + examples
3. **AWS deployment guide** - When ready for production

---

## 🎯 MVP Scope (Start Here)

**Must Have:**
- ✅ Add, edit, and delete assets from portfolio
- ✅ Manual price update from Yahoo Finance
- ✅ View current portfolio value and performance
- ✅ Calculate profit/loss per asset and total

**Nice to Have (Later):**
- ⏳ Price history charts and performance trends
- ⏳ Automatic price updates (scheduled background tasks)
- ⏳ Multi-user support with authentication
- ⏳ Export portfolio data (CSV, PDF)
- ⏳ Asset allocation visualization (pie charts)
- ⏳ Portfolio rebalancing suggestions
- ⏳ Historical performance tracking

---

## 📚 Learning Resources

### Backend
- **FastAPI:** https://fastapi.tiangolo.com/
- **SQLAlchemy:** https://docs.sqlalchemy.org/
- **Alembic:** https://alembic.sqlalchemy.org/
- **Docker Compose:** https://docs.docker.com/compose/
- **yfinance:** https://pypi.org/project/yfinance/

### Frontend (Simple React)
- **React Basics:** https://react.dev/learn (focus on: Components, Props, State)
- **Vite:** https://vitejs.dev/guide/
- **React Hooks:** Focus on `useState` and `useEffect` only initially
- **No need to learn:** Redux, React Router, TypeScript (for now)

### React Concepts You'll Need (Minimal):
1. **JSX** - Writing HTML in JavaScript
2. **Components** - Functions that return JSX
3. **Props** - Passing data between components
4. **useState** - Managing component state (form inputs, asset list)
5. **useEffect** - Fetching data from backend API
6. **Event Handlers** - onClick, onChange, onSubmit
7. **Conditional Rendering** - Show/hide elements
8. **Lists** - Rendering arrays of assets with `.map()`

### Example: Simple React Component (Don't worry, we'll build this together!)
```jsx
// AssetList.jsx - Shows all your assets
function AssetList({ assets }) {
  return (
    <table>
      <thead>
        <tr>
          <th>Symbol</th>
          <th>Type</th>
          <th>Quantity</th>
          <th>Current Value</th>
        </tr>
      </thead>
      <tbody>
        {assets.map(asset => (
          <tr key={asset.id}>
            <td>{asset.symbol}</td>
            <td>{asset.asset_type}</td>
            <td>{asset.quantity}</td>
            <td>R$ {asset.current_value}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
```
**That's it!** No magic, just a function that takes data and displays it. 🎯

---

**Document Version:** 2.1 - Ready for Implementation! ✅  
**Last Updated:** October 25, 2025  
**Stack Decision:** Simple React + FastAPI + PostgreSQL + Docker + Makefile  
**Status:** All architectural decisions complete (7/7)

