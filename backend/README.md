# Backend - FastAPI Application

## 📦 Requirements Files

We use separate requirements files for better organization:

### requirements.txt
**Core application dependencies** - Production-ready packages
```bash
pip install -r requirements.txt
```
Includes: FastAPI, SQLAlchemy, Alembic, yfinance, etc.

### requirements-lint.txt
**Code quality tools** - For linting, formatting, and type checking
```bash
pip install -r requirements-lint.txt
```
Includes: black, flake8, flake8-docstrings, mypy, sqlalchemy-stubs

### requirements-test.txt
**Testing dependencies** - For running tests
```bash
pip install -r requirements-test.txt
```
Includes: pytest, pytest-asyncio, httpx, pytest-cov
*Note: This also installs requirements.txt*

### requirements-dev.txt
**Development setup** - Everything you need for development
```bash
pip install -r requirements-dev.txt
```
Includes: ALL of the above (core + test + lint + dev tools)

---

## 🐳 Docker Usage

The Dockerfile automatically installs `requirements-dev.txt` which includes everything.

```bash
# Build the image (installs all dependencies)
make docker-build

# or
docker-compose build backend
```

---

## 🚀 Local Development Setup

**Recommended:** Run tests and linting locally for faster feedback!

```bash
# One-time setup (from project root)
make setup

# This will:
# 1. Install Python 3.11.9 via pyenv
# 2. Create a virtualenv named 'finance-webapp'
# 3. Set it as local version (creates .python-version with 'finance-webapp')
# 4. Install all dev dependencies into the isolated virtualenv

# Auto-activation: The virtualenv activates automatically when you cd into the project!
```

### Running Locally
```bash
# Run tests (fast! no Docker overhead)
make test

# Run linters
make lint

# Format code
make format

# Run the app locally (requires database running)
cd backend
uvicorn app.main:app --reload
```

**Note:** pyenv automatically uses Python 3.11 in this directory thanks to `.python-version` file.

### Docker Alternative
If you prefer to run everything in Docker:
```bash
make test-docker       # Tests in Docker
make lint-docker       # Linting in Docker
make format-docker     # Formatting in Docker
```

---

## 📝 Adding New Dependencies

1. **Production dependency** → Add to `requirements.txt`
2. **Test dependency** → Add to `requirements-test.txt`
3. **Linting tool** → Add to `requirements-lint.txt`
4. **Dev-only tool** → Add to `requirements-dev.txt`

Then rebuild the Docker image:
```bash
make docker-build
```

---

## 🧪 Testing

```bash
# Run tests in Docker
make test-backend

# or manually
docker-compose exec backend pytest tests/ -v
```

---

## 🎨 Code Quality

```bash
# Format code with black
make format

# Run linters (flake8 + mypy)
make lint

# Or run individually in Docker:
docker-compose exec backend black app/ tests/
docker-compose exec backend flake8 app/ tests/
docker-compose exec backend mypy app/
```

### Configuration Files
- `.flake8` - Flake8 linter configuration
- `mypy.ini` - Mypy type checker configuration
- `pyproject.toml` - Black formatter and pytest configuration

---

## 📊 Dependency Count

| File | Packages | Purpose |
|------|----------|---------|
| requirements.txt | 9 | Core app |
| requirements-lint.txt | 5 | Linting + Type checking |
| requirements-test.txt | 4 | Testing |
| requirements-dev.txt | ~18 | Everything |

