# Restaurant Order Processing Automation

**DEPI Graduation Project — Digital Egypt Pioneers Initiative (MCIT)**  
**Track:** `AI Automation Workflow with N8N Professional`  
**Live Admin Dashboard:** https://restourant21.vercel.app  

---

## Repository Deliverables

| Deliverable | Folder / File |
|---|---|
| **Project Source Code** | [`01_Project_Source_Code/`](./01_Project_Source_Code/) (157-node n8n workflow, `error depi` handler, PostgreSQL/Supabase DDL, Docker Compose, `.env.example`, README) |
| **Project Documentation (PDF)** | [`02_Project_Documentation/Project_Documentation_Restaurant_Order_Processing_Automation.pdf`](./02_Project_Documentation/Project_Documentation_Restaurant_Order_Processing_Automation.pdf) |
| **Project Proposal (PDF)** | [`02_Project_Documentation/Project_Proposal_Restaurant_Order_Processing_Automation.pdf`](./02_Project_Documentation/Project_Proposal_Restaurant_Order_Processing_Automation.pdf) & [`Restaurant-Order-Processing-Automation-Proposal.pdf`](./02_Project_Documentation/Restaurant-Order-Processing-Automation-Proposal.pdf) |
| **Presentation (PDF)** | [`03_Presentation/Restaurant_Order_Processing_Automation_Presentation.pdf`](./03_Presentation/Restaurant_Order_Processing_Automation_Presentation.pdf) |
| **Infographic (PNG & PDF)** | [`04_Infographic/Restaurant_Order_Processing_Automation_Infographic.png`](./04_Infographic/Restaurant_Order_Processing_Automation_Infographic.png) & [`Restaurant_Order_Processing_Automation_Infographic.pdf`](./04_Infographic/Restaurant_Order_Processing_Automation_Infographic.pdf) |

---

## Project Overview

An end-to-end, risk-aware AI restaurant order automation platform built on **n8n**, **Evolution API (WhatsApp)**, **Telegram Bot API**, **OpenRouter (`openai/gpt-4o-mini`, `temperature = 0`)**, **Google Gemini 3.5 Flash Lite** (Voice STT & Image OCR), and **Supabase / PostgreSQL**.

### Core Capabilities
- **Multi-Modal Ingestion:** Handles text, Egyptian Arabic voice notes, and dish/menu photos across WhatsApp (`/wha`), Telegram, and Webhooks (`13` POST endpoints).
- **Live Raw-Stock & Day Validation:** Verifies `available_days` and computes `available_units_today = raw_stock_qty × yield_per_unit` in real time.
- **2-Minute Duplicate Guard:** Intercepts repeated identical orders from the same normalized phone number within a 2-minute window.
- **4-Way Risk-Based Routing:**
  - **Low Risk:** Instant WhatsApp confirmation + kitchen ticket.
  - **Medium Risk:** Instant staff alert + **5-minute Wait Node** → automatic Branch Manager escalation.
  - **High Risk (`qty >= 15` / Food Allergy):** Halts auto-approval for owner/manager review.
  - **Direct Rejection:** Polite automated apology with available alternatives or pickup option.
- **Admin Dashboard (`restourant21.vercel.app`):** Live orders table, status controls, raw-stock update form, and daily Cron summary.

---

## Team Members

- **فارس عطاء السيد لاشين** — *Team Leader (Lead Workflow, Integration & Demo Engineer)*
- **مازن محمد فاروق الطير** — *AI, LLM Logic, Risk & Error Calibration Engineer*
- **عمر عفيفى عبدالوهاب احمد** — *Database, Inventory, Dashboard & Reporting Engineer*
- **محمد مجدي عبدالحميد ابراهيم** — *Risk Validation, Testing & Quality Assurance Lead*
- **آيه خالد يحي محمد** — *Admin Dashboard, Documentation & Rehearsal Coordinator*
