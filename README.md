# ClaimPilot — AI-Powered Insurance Claim Intelligence Platform

ClaimPilot is an end-to-end **Insurance Claim Verification & Compliance Platform**. It automates hospital bill and discharge-summary OCR verification, deterministic policy eligibility calculation, anomaly/risk screening, and grounded policy Q&A—giving claims officers an auditable, review-ready workspace while keeping humans in full control of the final decision.

- **Live Deployment (Render):** https://claimpilot-fr74.onrender.com
- **Interactive App (`/app`):** https://claimpilot-fr74.onrender.com/app

---

## Landing Page Preview

![ClaimPilot Landing Page](docs/screenshots/landing_page.jpg)

---

## Key Capabilities

### Member Portal (`/app`)
- **Account Registration & Policy Selection:** New members select a policy template, enter patient/hospital/claim details, and automatically generate a claim bundle.
- **Document Upload & Verification:** Upload hospital bills and discharge summaries (`.pdf`, `.txt`, `.png`, `.jpg`, `.jpeg`, up to 10 MB) with SHA-256 integrity hashing.
- **Automated OCR Cross-Checking:** Tesseract OCR + `pypdf` extract text and verify patient name, hospital, and diagnosis fields against claim records.
- **Estimated Claim Outcome:** Displays deterministic eligible amount, co-payment, deductible, and estimated payable amount.
- **Grounded Policy Q&A:** Ask plain-English questions about the assigned policy; retrieves relevant clauses via TF-IDF cosine similarity and optionally synthesizes answers with Gemini or an OpenAI-compatible LLM with page citations.

### Employee Operations Console (`/app`)
- **Claim Queue with Search & Status Filters:** Filter claims by status (`under_review`, `documents_pending`, `documents_requested`, `approved`, `rejected`) or search by claim ID, patient, or hospital.
- **Deterministic Financial Breakdown:** Transparent calculation of eligible amount, room-limit excess, co-payment, deductible, and final payable amount with policy reasoning.
- **Explainable Risk Screening:** Flags policy/member mismatches, sum-insured overages, room-charge anomalies, and document-integrity signals with a 0–100 score.
- **Protected Evidence Viewer:** Fetches claim documents with JWT Bearer authentication and opens them securely in-browser.
- **Claim Timeline & Audit History:** Full chronological status transitions and immutable employee review actions (`approved`, `rejected`, `documents_requested`) with notes.
- **Analytics Overview Dashboard:** Live metrics for total claims, approval rate, average processing time, claims by status, monthly claim volume, top hospitals, and recent activity.
- **Email Notification Hook:** Ready-to-wire SMTP notification module (`app/insurance/notifications.py`) triggered on claim status updates.

---

## Architecture

```text
Browser (Landing Page / React SPA)
  │  JWT Bearer Auth
  ▼
FastAPI (app/web.py)
  ├── /                       → Landing page (web/index.html)
  ├── /app                    → Built React SPA (frontend/dist)
  ├── /api/auth/*             → JWT login, signup, password setup
  ├── /api/users/*            → Member claim, OCR review, document uploads
  ├── /api/claims/*           → Queue, search, decision, risk, timeline, evidence, audit
  ├── /api/analytics/overview → Platform-wide metrics
  └── /api/policies/*         → TF-IDF policy search & grounded LLM Q&A
  │
  ├── SQLite (data/insurance.sqlite3, data/review_audit.sqlite3)
  ├── Local Claim & Policy Storage (data/claims/, data/external/curated/)
  ├── OCR & Extraction (Tesseract OCR, Pillow, pypdf)
  └── Optional LLM (Google Gemini generateContent or OpenAI-compatible API)
```

### Repository Map

| Path | Responsibility |
|---|---|
| `app/web.py` | FastAPI application, JWT middleware, all API routes, static serving |
| `app/insurance/auth.py` | JWT issuance/validation and password management |
| `app/insurance/database.py` | SQLite schema, idempotent seeding, document hashes, status history |
| `app/insurance/decision.py` | Claim/policy parsing and deterministic financial calculation |
| `app/insurance/risk.py` | Explainable anomaly & risk scoring engine |
| `app/insurance/review.py` | Seeded & generated-member OCR verification workflows |
| `app/insurance/documents.py` | TXT, PDF, and image text extraction |
| `app/insurance/ocr.py` | Tesseract OCR wrapper |
| `app/insurance/policy.py` | Policy PDF/text reader |
| `app/insurance/policy_search.py` | Page-aware policy chunking and TF-IDF cosine similarity search |
| `app/insurance/llm.py` | Grounded Q&A client for Gemini and OpenAI-compatible endpoints |
| `app/insurance/analytics.py` | Aggregate dashboard metrics and monthly/hospital breakdowns |
| `app/insurance/search_filter.py` | Paginated, sorted, filtered claim search and claim timeline |
| `app/insurance/notifications.py` | SMTP email notification hook (logs when SMTP is unconfigured) |
| `app/insurance/audit.py` | Immutable employee review action log |
| `frontend/src/main.jsx` | React SPA (Login, Signup, Member Portal, Employee Dashboard, Analytics) |
| `web/index.html` | Public landing page served at `/` |
| `Dockerfile` | Multi-stage Node + Python + Tesseract OCR image |
| `docker-entrypoint.sh` | First-run seed initialization for `/app/data` |
| `render.yaml` | Render.com free-tier Docker Blueprint |

---

## API Endpoints

| Route | Access | Purpose |
|---|---|---|
| `GET /` | Public | Landing page |
| `GET /app` | Public | React application |
| `GET /api/health` | Public | Health check (`{"status": "ok", "version": "2.0.0"}`) |
| `POST /api/auth/login` | Public | Authenticate employee or member and issue JWT |
| `GET /api/auth/signup-options` | Public | List available policy templates |
| `POST /api/auth/signup` | Public | Register member and generate claim bundle |
| `POST /api/auth/change-password` | Authenticated | Replace temporary or existing password |
| `GET /api/me` | Authenticated | Current user profile and role |
| `GET /api/users/{user_id}/claim` | Member owner | Member claim estimate and status |
| `GET /api/users/{user_id}/review` | Member/Employee | OCR verification results |
| `POST /api/users/{user_id}/documents` | Member owner | Upload `hospital_bill` or `discharge_summary` |
| `GET /api/claims` | Employee | List all claims |
| `GET /api/claims/search` | Employee | Filtered, sorted, paginated claim search |
| `GET /api/claims/{claim_id}/decision` | Employee | Deterministic financial decision |
| `GET /api/claims/{claim_id}/risk` | Employee | Explainable risk findings |
| `GET /api/claims/{claim_id}/timeline` | Employee | Chronological claim status history |
| `GET /api/claims/{claim_id}/documents` | Employee | List registered claim documents |
| `GET /api/claims/{claim_id}/documents/{path}` | Employee | Stream protected claim evidence file |
| `GET /api/claims/{claim_id}/review-actions` | Employee | List immutable review actions |
| `POST /api/claims/{claim_id}/review-actions` | Employee | Record `approved`, `rejected`, or `documents_requested` |
| `GET /api/analytics/overview` | Employee | Platform analytics metrics |
| `GET /api/policies/search` | Authenticated | TF-IDF policy clause search |
| `POST /api/policies/ask` | Authenticated | Grounded policy Q&A with citations |

---

## Demo Credentials (Seeded Data)

- **Employee:** `employee-001` / `employee123` *(forced to set a new ≥12-character password on first login)*
- **Member:** `user_001` / `member123`

---

## Local Development

### Prerequisites
- Python 3.11+
- Node.js 20+ (for rebuilding `frontend/dist`)
- Tesseract OCR installed (`C:\Program Files\Tesseract-OCR\tesseract.exe` on Windows, or `tesseract-ocr` on Linux)

### 1. Backend Setup

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -e .
Copy-Item .env.example .env
# Edit .env and set APP_JWT_SECRET (and optionally GEMINI_API_KEY)
.\.venv\Scripts\python.exe -m uvicorn app.web:app --reload
```

### 2. Frontend Setup

```powershell
cd frontend
npm install
npm run build   # Builds frontend/dist served by FastAPI at /app
# Or run dev server: npm run dev (http://127.0.0.1:5173)
```

### 3. Run Tests

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

All **40 backend tests** cover ground-truth loading, document extraction, OCR comparison, deterministic decisions, risk screening, policy search, LLM integration, audit logging, analytics, search/filtering, and notifications.

---

## Docker & Cloud Deployment

### Run Locally with Docker

```powershell
docker build -t claimpilot .
docker run --rm -p 8000:8000 `
  -e APP_JWT_SECRET="replace-with-a-long-random-secret" `
  -e GEMINI_API_KEY="your-key-if-needed" `
  -v claimpilot-data:/app/data `
  claimpilot
```

Open `http://localhost:8000` (landing page) and `http://localhost:8000/app` (dashboard).

### Deploy on Render (Free Tier Blueprint)

This repository includes `render.yaml` configured for Render's free Docker web service (`plan: free`, `healthCheckPath: /api/health`):

1. Push your repository to GitHub.
2. In [dashboard.render.com](https://dashboard.render.com/), choose **New + → Blueprint** and select the repository.
3. Set `GEMINI_API_KEY` (optional) and click **Apply**.
4. Render automatically builds `Dockerfile`, generates `APP_JWT_SECRET`, and seeds `/app/data` on startup via `docker-entrypoint.sh`.

### Environment Variables

See `.env.example` for all supported variables:
- `APP_JWT_SECRET` *(required)* — Secret used to sign JWT tokens
- `GEMINI_API_KEY` / `GEMINI_MODEL` *(optional)* — Native Google Gemini API for policy Q&A
- `LLM_API_KEY` / `LLM_API_URL` / `LLM_MODEL` *(optional)* — OpenAI-compatible fallback (e.g., OpenAI or Ollama)
- `SMTP_HOST` / `SMTP_USER` / `SMTP_PASS` / `SMTP_FROM` *(optional)* — Email notifications on claim status changes
