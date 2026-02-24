# AGENT.md — Kiryana Dukaan WhatsApp Agent
> **For any new AI/LLM joining this project: Read this file first. It tells you everything about what we are building and why.**

---

## 🎯 What We Are Building

A **WhatsApp-based AI agent** for Pakistani kiryana (general store) shopkeepers.

The shopkeeper interacts entirely through **WhatsApp** — voice notes in Urdu, text, or photos. No app to download, no training needed, no behavior change required. The interface they already use every day (WhatsApp) becomes their entire business assistant.

---

## 🔥 The Core Problem We Discovered (User Research)

We interviewed a real kiryana shop owner (the developer's brother). Key findings:

| Problem | What He Said |
|---|---|
| Monthly profit? | "No idea" |
| Udhaar given? | "No idea" |
| Inventory value? | "Around 2-3 lac, not exact" |
| Stock awareness? | "When customer asks, then we realize it's gone" |
| Most frustrating daily task? | "Hisaab kitaab" (accounting) |
| What would he change? | "Stop giving udhaar" |
| Mice damage? | "₨400–1000 daily loss" |
| Small change (chilar)? | He brought this up himself — deeply annoyed |

**Root Insight:** The shopkeeper is running a ₨2–3 lac business completely blind. Every decision is gut feeling. Every loss is invisible until it's too late.

---

## 🚀 Phase 1: Udhaar Management Agent (CURRENT FOCUS)

### The Real Problem with Udhaar
It's NOT that shopkeepers can't track udhaar. Notebooks exist. Khata apps exist.

**The real pain: He cannot bring himself to ask for the money back.**
- It's awkward. It damages relationships.
- Many customers never pay. He just absorbs the loss silently.
- He would rather stop giving udhaar than track it better.

### Our Differentiator
**The agent texts the customer for him. Shopkeeper never has the awkward conversation.**

```
Customer: Ahmed
Udhaar: ₨500 since 12 days

Agent automatically sends to Ahmed on WhatsApp:
"Bhai Ahmed, Kareem Store ki taraf se yaad dahaani —
aapki ₨500 ki payment 12 din se pending hai. Shukriya 🙏"
```

The shopkeeper stays out of it. The agent takes the responsibility.

### Phase 1 Feature Set
1. **Log udhaar by voice** → "Ahmed ne 500 ka saman liya udhaar par"
2. **Query udhaar** → "Ahmed pr kitna baaki hai?"
3. **Log partial payment** → "Ahmed ne 200 diye"
4. **Auto-reminder to customer** → Agent texts customer on WhatsApp automatically
5. **Daily udhaar summary** → "Aaj 3 customers ne udhaar liya, total ₨1,200"
6. **Monthly udhaar report** → Who owes what, for how long

---

## 💡 Ideas Not Yet Implemented (Future Imagination)

### Udhaar Intelligence
- **Customer Udhaar Score** — Ahmed: 3/10 (rarely pays on time). Visible before giving udhaar.
- **Smart Reminder Timing** — Agent knows Ahmed gets salary on 1st, reminds on 2nd.
- **Udhaar Limit per Customer** — "Ahmed ki limit ₨1000 hai, ab mat dena."
- **Soft Decline Script** — Agent suggests polite way to say no: "Bhai abhi credit band hai."
- **Dispute Resolution** — Both shopkeeper and customer can see the same log. Ends "meine diye the" arguments.
- **Group/Family Udhaar** — "Rehman Khan family ki total udhaar ₨2,300 hai."

### Inventory (Phase 2)
- **Receipt Photo → Auto Stock Log** — Shopkeeper photographs distributor bill → Agent reads it via OCR → logs entire purchase in seconds → confirms back.
- **Stock Depletion Alerts** — Based on purchase date + historical patterns: "Surf Excel 3 din mein khatam hogi."
- **Shelf Photo Analysis** — Weekly shelf photo → AI estimates current stock levels.

### Finance (Phase 3)
- **Daily Profit Summary** — "Aaj ₨4,500 ki sale, estimated ₨540 munafa."
- **Suspicious Loss Detection** — "30 Pepsi aayi, 18 biki, 12 missing. Check karo."
- **Distributor Overcharge Alert** — Agent knows market rates. Flags overcharging.
- **Monthly Business Report** — Full P&L, top customers, worst udhaar defaulters.

### Seasonal & Predictive
- **Seasonal Demand Warning** — "Eid 3 hafte mein hai — last year double mithai ka stock rakha tha."
- **Category-based Cash Flow** — "Cosmetics mein zyada margin hai, zyada rakhein."

---

## 👤 Target User

- **Who:** Solo Pakistani kiryana shopkeeper (runs shop alone or with 1 helper)
- **Age:** 25–55
- **Tech literacy:** Uses WhatsApp daily. Does NOT use business apps.
- **Language:** Urdu (primary), may mix regional languages
- **Already has:** Android phone, WhatsApp, distributor bills (handwritten)
- **Does NOT have:** POS system, accounting software, barcode scanner

---

## 🏗️ Tech Stack (Confirmed)

- **WhatsApp Interface:** Meta WhatsApp Cloud API (direct — no Twilio needed, free for service msgs)
- **Orchestration:** N8N Cloud (webhook-capable)
- **AI/LLM:** Gemini 2.5 Flash (voice transcription + NLU) — free tier: 250 RPD
- **Database:** Supabase (PostgreSQL) — free tier: 500MB
- **Voice:** Gemini 2.5 Flash native audio input (supports Urdu)
- **Hosting:** N8N Cloud + Supabase Cloud (both free tier)

---

## 📐 Design Principles (Never Violate These)

1. **Zero friction** — If it requires more than sending a WhatsApp message, it's too hard.
2. **Urdu-first** — All responses in Urdu. All voice in Urdu. No English forms.
3. **Forgiving input** — "ahmed ka 500 tha" and "Ahmed pr paanch so rupay udhaar" mean the same thing. Accept both.
4. **Always confirm before logging** — "Yeh samajh aaya: Ahmed ko ₨500 udhaar. Sahi hai?"
5. **One problem at a time** — Build Udhaar. Test it. Then add inventory. Then finance.
6. **Real user validation** — Every feature tested with the real shopkeeper (developer's brother) before building next.

---

## 📊 Current Status

- [x] Problem discovery complete
- [x] User research done (real interview)
- [x] Phase 1 defined: Udhaar auto-reminder agent
- [x] Conversation flows designed (see PRODUCT_SPEC.md)
- [x] Tech stack confirmed (Meta Cloud API + N8N + Gemini 2.5 Flash + Supabase)
- [x] DB schema + functions built (Supabase)
- [x] N8N main workflow built (WhatsApp trigger → shop lookup → agent)
- [x] N8N tools sub-workflow built (log_udhaar, log_payment, query_balance, list_all_customers)
- [x] Voice note support added (Gemini 2.5 Flash audio transcription)
- [x] Postgres-backed conversation memory (per-shopkeeper session)
- [x] **Phase 1 LIVE — tested and working in production** ✅
- [ ] Phase 1 validation: 2-week daily usage test (in progress)
