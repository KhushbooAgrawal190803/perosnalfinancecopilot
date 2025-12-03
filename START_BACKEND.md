# Start Backend

## Option 1: Docker (Recommended)

**Make sure Docker Desktop is running first!**

```bash
cd backend
docker-compose up -d
```

Check status:
```bash
docker-compose ps
```

View logs:
```bash
docker-compose logs -f
```

## Option 2: Local Python

```bash
cd backend
python -m venv venv
venv\Scripts\activate  # Windows
pip install -r requirements.txt
uvicorn main:app --reload
```

## Verify

Open: http://localhost:8000/docs

You should see the API documentation.

