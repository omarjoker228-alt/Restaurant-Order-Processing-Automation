# Restaurant Order Processing Automation

**DEPI Graduation Project — Track:** `AI Automation Workflow with N8N Professional`  
**Repository:** https://github.com/omarjoker228-alt/Restaurant-Order-Processing-Automation/tree/main  
**Live Admin Dashboard:** https://restourant21.vercel.app  

---

## 1. Overview

**Restaurant Order Processing Automation** is an end-to-end AI-powered restaurant order ingestion, validation, risk-based routing, and customer communication system built on **n8n**, **Supabase / PostgreSQL**, **Evolution API (WhatsApp)**, **Telegram Bot API**, **OpenRouter (`openai/gpt-4o-mini`)**, and **Google Gemini (`models/gemini-3.5-flash-lite`)**.

Instead of relying on manual POS entry or third-party delivery marketplaces (which charge 15%–30% commission), the platform automates direct restaurant channels (WhatsApp, Telegram, and the Restaurant Web Dashboard) using a 157-node orchestration workflow (`..` / `ID: 3aXDdwbXO1LEQoN2`) paired with a dedicated error-handling workflow (`error depi` / `ID: Nlda4QCK9zhZ7tUB`).

---

## 2. Repository Structure

```text
01_Project_Source_Code/
├── workflows/
│   ├── restaurant-order-processing-automation.json   # Main 157-node n8n workflow
│   └── error-handler-depi.json                       # Linked Error Trigger workflow
├── database/
│   └── schema.sql                                    # PostgreSQL / Supabase DDL
├── docker-compose.yml                                # n8n + PostgreSQL + Evolution API stack
├── .env.example                                      # Environment variable template
└── README.md                                         # Setup, architecture & execution guide
```

---

## 3. System Requirements

- **Docker Engine** 24.0+ & **Docker Compose** v2+
- **n8n** v1.80+ (Self-Hosted Docker or Cloud)
- **PostgreSQL 16** / **Supabase** project (with Storage bucket configured for WhatsApp media)
- **Evolution API** (`http://evolution-api:8080`, instance `omar-wa`) for WhatsApp Business messaging
- API Credentials configured in n8n:
  - `httpHeaderAuth` (Evolution API key)
  - `supabaseApi` & `postgres` (Supabase / PostgreSQL connection)
  - `openRouterApi` (`openai/gpt-4o-mini` for `AI Agent1`)
  - `googlePalmApi` (`models/gemini-3.5-flash-lite` for voice transcription & image analysis)
  - `telegramApi` (Telegram Trigger & Error Notifications)

---

## 4. Installation & Local Execution

1. **Clone the repository and configure environment variables:**
   ```bash
   git clone https://github.com/omarjoker228-alt/Restaurant-Order-Processing-Automation.git
   cd Restaurant-Order-Processing-Automation/01_Project_Source_Code
   cp .env.example .env
   ```
2. **Start the containerized stack:**
   ```bash
   docker compose up -d
   ```
3. **Initialize the database schema:**
   - Apply `database/schema.sql` on your Supabase SQL Editor or local PostgreSQL container.
   - Seed `public.menu_items`, `public.thresholds`, and `whatsapp.configurations`.
4. **Import workflows into n8n:**
   - Open n8n UI (`http://localhost:5678`).
   - Import `workflows/error-handler-depi.json` first and activate it.
   - Import `workflows/restaurant-order-processing-automation.json`, bind the credentials (`Evolution API`, `Supabase`, `Postgres`, `OpenRouter`, `Google Gemini`, `Telegram`), verify `Settings -> Error Workflow` points to `error depi`, and publish/activate.

---

## 5. Webhook Endpoints (API Reference)

| Endpoint Path | Method | Purpose |
|---|---|---|
| `/webhook/wha` | `POST` | Evolution API WhatsApp incoming message & media ingestion |
| `/webhook/create-order` | `POST` | Direct order creation via SQL `INSERT INTO orders` + confirmation |
| `/webhook/res-created` | `POST` | Website `order.created` event, large-order check (`qty >= 15`), WhatsApp confirmation |
| `/webhook/res-ready` | `POST` | Notify customer & owner when order status becomes Ready |
| `/webhook/res-cancelled` | `POST` | Notify customer when order is cancelled |
| `/webhook/res-cancel-request` | `POST` | Route customer cancellation requests |
| `/webhook/res-Delivery` | `POST` | Handle delivery dispatch events from dashboard |
| `/webhook/res-offers` | `POST` | Broadcast promotional offers (text + optional image) in batches |
| `/webhook/res-human-reply` | `POST` | Relay manual staff reply from Admin Dashboard to customer WhatsApp |
| `/webhook/res-booking-Table` | `POST` | Confirm table reservation requests |
| `/webhook/res-Customer-opinions` | `POST` | Capture post-order customer feedback |
| `/webhook/restaurant-get-menu` | `POST` | Return available menu items (`WHERE available = true`) |
| `/webhook/res-wipe-all` | `POST` | Admin Dashboard wipe of WhatsApp tables & Supabase Storage media |

---

## 6. Team Members

| Member | Role |
|---|---|
| **فارس عطاء السيد لاشين** | Team Leader — Lead Workflow, Integration & Demo Engineer |
| **مازن محمد فاروق الطير** | AI, LLM Logic, Risk & Error Calibration Engineer |
| **عمر عفيفى عبدالوهاب احمد** | Database, Inventory, Dashboard & Reporting Engineer |
| **محمد مجدي عبدالحميد ابراهيم** | Risk Validation, Testing & Quality Assurance Lead |
| **آيه خالد يحي محمد** | Admin Dashboard, Reporting, Documentation & Rehearsal Coordinator |
