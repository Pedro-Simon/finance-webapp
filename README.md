# Finance Portfolio Management App

A personal investment portfolio tracker to manage and value your assets (stocks, "renda fixa", papers, crypto) with real-time price updates from Yahoo Finance.

## 🚀 Quick Start

```bash
make setup          # One-time setup
make docker-build   # Build containers
make db-create      # Setup database
make migrate        # Run migrations
make dev            # Start app (http://localhost:3000)
```

## 📚 Documentation

- **[START_HERE.md](docs/START_HERE.md)** - 👋 New? Start here for a guided introduction
- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Complete architecture and technology decisions
- **[DECISIONS.md](docs/DECISIONS.md)** - Quick summary of all key decisions
- **[FINAL_STRUCTURE.md](docs/FINAL_STRUCTURE.md)** - Complete folder structure and organization

## 🛠️ Technology Stack

**Backend:** FastAPI + SQLAlchemy + PostgreSQL + Alembic  
**Frontend:** React 18 + Vite  
**Infrastructure:** Docker + Docker Compose + Makefile  
**Finance Data:** Yahoo Finance API (via yfinance)

## 📋 Features (MVP)

- ✅ Add, edit, and delete assets from portfolio
- ✅ Manual price updates from Yahoo Finance
- ✅ View portfolio value and performance
- ✅ Calculate profit/loss per asset and total
- ✅ Support for Brazilian stocks, US stocks, crypto, ETFs

## 🎯 Asset Symbol Format

| Asset Type | Example |
|------------|---------|
| Brazilian Stocks | `PETR4.SA`, `VALE3.SA` |
| US Stocks | `AAPL`, `GOOGL` |
| Crypto | `BTC-USD`, `ETH-USD` |
| Brazilian ETFs | `BOVA11.SA` |

## 💻 Development

### Available Commands

```bash
make help           # Show all commands
make dev            # Start all services
make db-start       # Start database
make backup         # Backup database
make logs           # View logs
```

### Access Points

- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:8000
- **API Docs:** http://localhost:8000/docs

## 📝 Status

**Current Phase:** Makefile Complete ✅  
**Next Phase:** Backend & Frontend Initialization (requirements.txt, package.json, basic apps)  
**Version:** 1.0.0 (MVP in development)

## 🤝 Contributing

This is a personal learning project. All feedback and suggestions welcome!

## 📄 License

MIT License - See [LICENSE](LICENSE) file for details
