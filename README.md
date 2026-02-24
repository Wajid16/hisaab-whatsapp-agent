<div align="center">

# 🧾 Hisaab
### *AI-Powered WhatsApp Bookkeeping Agent for Pakistani Kiryana Shops*

[![WhatsApp](https://img.shields.io/badge/WhatsApp-Cloud_API-25D366?style=for-the-badge&logo=whatsapp&logoColor=white)](https://developers.facebook.com/docs/whatsapp)
[![N8N](https://img.shields.io/badge/N8N-Workflow-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://n8n.io)
[![Gemini](https://img.shields.io/badge/Gemini_2.5_Flash-AI-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://aistudio.google.com)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com)

**Log udhaar. Track payments. Query balances. All via WhatsApp. In Urdu. By voice.**

</div>

---

## 🎯 The Problem

Pakistani kiryana (grocery) shopkeepers run ₨2–3 lac businesses **completely blind**:

- Udhaar (credit) is tracked in notebooks — or not at all
- They can't bring themselves to ask customers for money back (social pressure)
- They absorb silent losses every day

**Khata apps exist. But shopkeepers don't use them.** They already use WhatsApp all day.

---

## 💡 The Solution

**Hisaab** turns WhatsApp into a complete bookkeeping assistant.

```
SHOPKEEPER (voice note): "Ahmed ne 500 ka saman liya udhaar par"

HISAAB:  "Ahmed ka darj karun?
          🛒 Mixed items: ₨500
          (haan/nahi)"

SHOPKEEPER: "haan"

HISAAB:  "✅ Darj ho gaya!
          Ahmed ka total baaki: ₨1,500"
```

No app. No training. No behavior change. **Just WhatsApp.**

---

## ✨ Features (Phase 1 — Live)

| Feature | How to Use |
|---------|-----------|
| Log udhaar by voice or text | *"Ahmed ne 2kg chawal 350 liye udhaar par"* |
| Log payment | *"Ahmed ne 200 rupay diye"* |
| Query a customer's balance | *"Ahmed ka kitna baaki hai?"* |
| See itemized transaction history | *"Ahmed ki detail do"* |
| List all pending customers | *"sab ka hisaab batao"* |
| Voice note support (Urdu) | Send any voice note — Gemini transcribes it |
| Multi-shop support | Each shop identified by its WhatsApp number |
| Confirmation gate | Agent always asks before logging any data |

---

## 🏗️ Architecture

```
WhatsApp Message
      │
      ▼
[If1] Filter: text or audio only (drops reactions, stickers)
      │
      ▼
[Extract Message] Parse sender phone, message type, content
      │
      ▼
[Lookup Shop] Supabase: is this phone registered?
      │
      ├── NOT REGISTERED ──► Static reply (registration info)
      │
      └── REGISTERED
            │
            ▼
      [Build Agent Context] Merge shop data + message data
            │
            ├── AUDIO ──► Download ──► Transcribe (Gemini) ──► Set Text
            │
            └── TEXT ──────────────────────────────────────────┘
                  │
                  ▼
         [Hisaab Agent] Gemini 2.5 Flash
           ├── Postgres Memory (last 6 turns per shopkeeper)
           ├── Tool: log_udhaar
           ├── Tool: log_payment
           ├── Tool: query_balance
           └── Tool: list_all_customers
                  │
                  ▼
         [Send Message] WhatsApp reply to shopkeeper

Tools Sub-Workflow (called by Agent):
  Switch on action ──► Build body ──► Supabase RPC / REST ──► Format Response
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Messaging** | Meta WhatsApp Cloud API (direct — free tier) |
| **Orchestration** | N8N Cloud (visual workflow + sub-workflow tools) |
| **AI / NLU** | Gemini 2.5 Flash (intent + Roman Urdu + fallback) |
| **Voice** | Gemini 2.5 Flash Audio (native Urdu transcription) |
| **Database** | Supabase PostgreSQL (RPC functions + REST API) |
| **Memory** | Supabase Postgres via N8N (per-shopkeeper sessions) |

All free tiers — **zero hosting cost** for a small shop.

---

## 🗂️ Project Structure

```
Hisaab/
├── README.md
├── AGENT.md                        ← Project vision & research
├── PRODUCT_SPEC.md                 ← Conversation flows & edge cases
├── ROADMAP.md                      ← Phase 2+ plans
├── SETUP_GUIDE.md                  ← Full step-by-step setup
├── SKILL.md                        ← Build conventions & principles
├── db/
│   ├── schema.sql                  ← All tables + indexes + RLS
│   ├── functions.sql               ← Supabase RPC functions
│   └── seed.sql                    ← Test data
└── n8n/
    ├── hisaab_agent_workflow.json          ← Main WhatsApp → Agent workflow
    └── hisaab_tools_subworkflow.json       ← 4 tool handlers (sub-workflow)
```

---

## 🚀 Quick Setup

> Full instructions in [SETUP_GUIDE.md](./SETUP_GUIDE.md)

**You'll need:**
- Meta WhatsApp Cloud API credentials (free)
- Supabase project (free — 500MB)
- N8N Cloud account (free tier)
- Google AI Studio API key for Gemini (free — 250 RPD)

**Steps:**
1. Run `db/schema.sql` → `db/functions.sql` → `db/seed.sql` in Supabase SQL Editor
2. Configure N8N credentials (WhatsApp, Supabase, Gemini, Postgres)
3. Import `n8n/hisaab_tools_subworkflow.json` → note its workflow ID
4. Import `n8n/hisaab_agent_workflow.json` → link sub-workflow ID + credentials
5. Activate both workflows → paste webhook URL into Meta developer portal

---

## 💬 Sample Conversations

<details>
<summary><b>Log Udhaar with Items</b></summary>

```
Shopkeeper: "Siraj ne 2kg chawal 350 aur 250g tail 130 liye"

Hisaab: "Siraj ka darj karun?
         🛒 chawal 2kg: ₨350
         🛒 tail 250g: ₨130
         💰 Total: ₨480
         (haan/nahi)"

Shopkeeper: "haan"

Hisaab: "✅ Darj ho gaya!
         Siraj ka total baaki: ₨1,980"
```
</details>

<details>
<summary><b>Query Balance with History</b></summary>

```
Shopkeeper: "Ahmed ka hisaab batao"

Hisaab: "📋 Ahmed ka hisaab:

         📅 24 Feb — 🛒 doodh 800ml ₨80, chawal 2kg ₨350 → ₨430 udhaar
         📅 20 Feb — ₨200 payment ✅
         📅 15 Feb — 🛒 aata 5kg ₨600 → ₨600 udhaar

         💰 Total baaki: ₨830"
```
</details>

<details>
<summary><b>List All Customers</b></summary>

```
Shopkeeper: "sab ka hisaab batao"

Hisaab: "📋 Pending Udhaar:

         1. Ahmed — ₨830
         2. Rehman — ₨1,200
         3. Siraj — ₨480

         💰 Total: ₨2,510 (3 customers)"
```
</details>

---

## 🗺️ Roadmap

- **Phase 1** ✅ — Udhaar tracking via WhatsApp (live)
- **Phase 2** 🔜 — Inventory via distributor receipt photo (OCR)
- **Phase 3** 📋 — Daily sales + profit/loss summary
- **Phase 4** 📋 — Distributor price intelligence
- **Phase 5** 📋 — Multi-shop SaaS

---

## 🔑 Design Principles

1. **Zero friction** — If it requires anything beyond a WhatsApp message, redesign it
2. **Urdu-first** — Roman Urdu responses always. Never English.
3. **Confirm before write** — Agent always asks "haan/nahi?" before logging
4. **Voice primary** — Voice notes are first-class input
5. **One problem at a time** — Ship Phase 1. Validate. Then build Phase 2.

---

## 👤 Author

**Wajid Javed** — [wajidjaved160@gmail.com](mailto:wajidjaved160@gmail.com)

*Built for Pakistani kiryana shopkeepers. Validated with real user research.*

---

<div align="center">
<sub>Built with ❤️ for the Pakistani small business owner</sub>
</div>
