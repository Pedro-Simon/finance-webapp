# Architecture Decisions Summary

**Status:** ✅ All decisions complete - Ready to build!  
**Date:** October 25, 2025

---

## 🎯 Application Scope
**Focus:** Portfolio management only (no expenses tracking)
- Track assets (stocks, renda fixa, papers, crypto)
- View portfolio value and performance
- Manual price updates from Yahoo Finance

---

## 🛠️ Technology Stack

### Backend
- **Framework:** FastAPI
- **ORM:** SQLAlchemy 2.0
- **Migrations:** Alembic
- **Database:** PostgreSQL 15
- **Finance API:** yfinance

### Frontend
- **Framework:** React 18 + Vite
- **Complexity:** Simple (no Redux, no Router initially)
- **Styling:** Plain CSS
- **HTTP:** fetch API (built-in)

### Infrastructure
- **Containers:** Docker + Docker Compose
- **Python Management:** pyenv
- **Task Runner:** Makefile (simplifies all commands)
- **Deployment Target:** AWS (later)

---

## 🔑 Key Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **Authentication** | Single-user (no auth) | Simpler start, add later if needed |
| **Currency** | BRL only | No exchange rate complexity |
| **Price Updates** | Manual (button click) | Simple, no background jobs |
| **Symbol Format** | Yahoo Finance standard | `PETR4.SA`, `AAPL`, `BTC-USD` |
| **Backups** | SQL dumps + volume backups | Portable and reliable |
| **Frontend Complexity** | Start simple | Learn React basics first |
| **Developer Tools** | Makefile + pyenv | Easy commands, consistent environment |

---

## 📊 Database Schema

```
users (single user initially)
  - id, email, password_hash, created_at

assets
  - id, user_id, symbol, asset_type, quantity
  - purchase_price, purchase_date, notes

asset_prices
  - id, symbol, price, currency, updated_at
```

---

## 🚀 MVP Features (First Version)

✅ **Must Have:**
1. Add/Edit/Delete assets
2. Manual price update button
3. View portfolio dashboard
4. Calculate profit/loss

⏳ **Later:**
- Charts and visualizations
- Automatic scheduled updates
- Multi-user with authentication
- Export data (CSV/PDF)

---

## 📝 Symbol Format Guide

| Asset Type | Example Symbol | Format |
|------------|----------------|--------|
| Brazilian Stocks (B3) | `PETR4.SA` | `[TICKER][TYPE].SA` |
| US Stocks | `AAPL` | `[TICKER]` |
| Crypto | `BTC-USD` | `[CRYPTO]-USD` |
| Brazilian ETFs | `BOVA11.SA` | `[TICKER].SA` |

---

## 💾 Backup Strategy

**Development:** Manual SQL dumps before major changes
```bash
./scripts/backup.sh  # Creates timestamped SQL file
```

**Production (future):**
- Daily automated SQL dumps
- Weekly volume backups
- Store offsite (S3, etc.)

---

## 🎓 Learning Approach

**Backend:** Build together, learn FastAPI + SQLAlchemy
**Frontend:** Start with 4 simple React components
**Docker:** Learn as we go, practical examples

No need to learn everything upfront - we'll build incrementally!

---

## 🛠️ Makefile Commands (Quick Reference)

### Getting Started
```bash
make setup          # One-time setup (pyenv, dependencies)
make dev            # Start everything
make help           # Show all commands
```

### Database
```bash
make db-start       # Start database
make db-stop        # Stop database
make db-shell       # Open PostgreSQL shell
make backup         # Backup database
```

### Development
```bash
make dev-backend    # Run backend only
make dev-frontend   # Run frontend only
make logs           # View logs
make clean          # Clean up containers
```

**Why Makefile?**
- No need to remember long Docker commands
- Consistent across team members
- Easy to add new commands as needed
- Self-documenting (`make help`)

---

## ✅ Ready to Start!

All decisions made. Next step: **Create project structure and start building!** 🚀

