# NihonMate Local Installation & Run Guide

## Prerequisites
- Docker Desktop (with WSL2 on Windows)
- Java 17+ & Maven (optional if running via Docker)
- Python 3.11+ & pip (optional if running via Docker)
- Node.js 20+ & npm (optional if running via Docker)
- Ollama (`https://ollama.com`) for local LLM inference

## Start Commands
- All services: `docker compose up --build`
- Train intent ML models: `cd ai-services && python -m app.ml.train`
- Backend dev: `cd backend && mvn spring-boot:run`
- AI service dev: `cd ai-services && uvicorn app.main:app --reload --port 8000`
- Frontend dev: `cd frontend && npm install && npm run dev`

## Local URLs
- Frontend: http://localhost:5173
- Backend API: http://localhost:8080
- AI FastAPI Docs: http://localhost:8000/docs
- PostgreSQL: localhost:5432
