# SKILL.md — How We Work On This Project

> Working conventions, thinking frameworks, and rules for consistent execution.
> Any AI working on this project must follow these.

---

## 🧠 How We Think About Features

Before building anything, answer these 3 questions:
1. **Does the shopkeeper have to change any existing behavior?** If yes, redesign.
2. **Can it be done in one WhatsApp message?** If not, simplify.
3. **Would a 45-year-old shopkeeper with no app experience understand this?** If not, simplify.

---

## 🔁 Our Build Process

```
Identify ONE problem
    ↓
Design conversation flow (what user says → what agent responds)
    ↓
Build minimal version
    ↓
Test with real user (brother's shop)
    ↓
Iterate based on real feedback
    ↓
Add next feature
```

Never skip user testing. Never assume. Always validate with the real person.

---

## 💬 Conversation Flow Design Rules

Every agent interaction must have:
- **Trigger** — What the user says/sends
- **Agent action** — What it does internally
- **Agent response** — What it says back (in Urdu)
- **Confirmation step** — Always confirm before logging

### Example Format:
```
USER: [voice note] "Ahmed ne 500 ka saman liya udhaar par"
TRANSCRIBE: "Ahmed ne 500 ka saman liya udhaar par"
UNDERSTAND: customer=Ahmed, amount=500, type=udhaar, date=today
CONFIRM: "Samajh aaya: Ahmed ko ₨500 udhaar diya aaj. Sahi hai? (haan/nahi)"
USER: "haan"
LOG: Insert record to database
RESPOND: "✅ Ahmed ka ₨500 udhaar darj ho gaya."
```

---

## 🗄️ Database Conventions

### Udhaar Table
```sql
udhaar_records:
  id (uuid)
  shop_id (fk)
  customer_name (text)
  customer_phone (text, optional)
  amount (numeric)
  date_given (timestamp)
  date_due (timestamp, optional)
  amount_paid (numeric, default 0)
  status (enum: pending, partial, cleared)
  reminder_count (int, default 0)
  last_reminder_sent (timestamp)
  notes (text)
```

### Customers Table
```sql
customers:
  id (uuid)
  shop_id (fk)
  name (text)
  phone (text)
  udhaar_score (0-10, calculated)
  total_udhaar_given (numeric)
  total_udhaar_recovered (numeric)
  udhaar_limit (numeric, set by shopkeeper)
  created_at (timestamp)
```

---

## 🌐 Tech Stack Reference

| Layer | Tool | Why |
|---|---|---|
| WhatsApp | Meta WhatsApp Cloud API | Direct — free for service messages, no Twilio needed |
| Orchestration | N8N Cloud | Visual workflows, webhook support, sub-workflow tools |
| AI/LLM | Gemini 2.5 Flash | NLU + intent + Roman Urdu — free tier: 250 RPD |
| Database | Supabase (PostgreSQL) | Free tier 500MB, real-time, built-in RPC functions |
| Voice Transcription | Gemini Audio API (native) | Native Urdu/Roman Urdu support |
| Conversation Memory | Supabase Postgres (via N8N) | Per-shopkeeper session memory (last 6 turns) |
| OCR (bills) | Gemini Vision | Phase 2 — handwritten Urdu/English bills |

---

## 🚫 Things We Do NOT Do

- Do NOT build a mobile app. WhatsApp only.
- Do NOT use English in agent responses. Urdu only.
- Do NOT add a feature without real user testing.
- Do NOT build Phase 2 until Phase 1 is working and validated.
- Do NOT require shopkeeper to type long text. Voice is primary input.
- Do NOT make onboarding complex. First message should work immediately.

---

## ✅ Definition of "Done" for Phase 1

A feature is done when:
1. The developer's brother has used it in real shop conditions
2. He did not ask for help or instructions
3. He used it again the next day without being reminded

---

## 📁 Project File Structure

```
/Brainstroming
  AGENT.md              ← What we're building and why (start here)
  SKILL.md              ← How we work (this file)
  PRODUCT_SPEC.md       ← Detailed feature specs and conversation flows
  ROADMAP.md            ← Phase 2+ roadmap
  SETUP_GUIDE.md        ← Step-by-step setup for new developers
  /db
    schema.sql          ← All tables + indexes + RLS (run first)
    functions.sql       ← Supabase RPC functions (run after schema)
    seed.sql            ← Test shop data (replace phone number before running)
  /n8n
    hisaab_agent_workflow.json       ← Main WhatsApp → Agent workflow
    hisaab_tools_subworkflow.json    ← Sub-workflow: 4 tool handlers
```

---

## 🧪 Testing Protocol

For every new feature:
1. Test with happy path first (everything goes right)
2. Test with typos and informal Urdu
3. Test with wrong names (similar sounding names)
4. Test what happens when user says "nahi" at confirmation
5. Test with voice note in noisy environment
