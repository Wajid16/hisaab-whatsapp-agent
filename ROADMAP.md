# ROADMAP.md — Hisaab Agent: Build Phases

---

## 🏗️ Phase 1: Udhaar Agent ← WE ARE HERE

**Goal:** Solve the udhaar social awkwardness problem. Build trust with shopkeeper.

**Features:**
- Log udhaar by voice note
- Query any customer's balance
- Log partial payments
- Auto-remind customers on WhatsApp
- Daily udhaar summary
- Customer udhaar score

**Success Gate:** Brother uses it daily for 2 weeks without prompting.

---

## 📦 Phase 2: Inventory via Receipt Photo

**Goal:** Solve stock blindness using the distributor bill photo.

**Features:**
- Send photo of distributor bill → agent reads and logs all items
- Ask stock queries: "Surf Excel kitna bacha?"
- Depletion alerts: "Surf Excel 3 din mein khatam hogi"
- Weekly shelf photo → stock estimation

**Requires Phase 1 success first.**

---

## 💰 Phase 3: Daily Business Pulse

**Goal:** Give shopkeeper basic profit/loss awareness.

**Features:**
- End-of-day voice log: "Aaj ₨4,500 ki sale hui"
- Agent tracks and estimates profit
- Monthly business health report
- Top selling items by month
- Worst udhaar customers by loss

---

## 🏭 Phase 4: Distributor Intelligence

**Goal:** Give shopkeeper negotiating power vs distributor.

**Features:**
- Track prices paid to each distributor over time
- Alert when price increases abnormally
- Compare distributors on same product
- Suggest when to push back on pricing

---

## 🌍 Phase 5: Scale Beyond One Shop

**Goal:** Turn this into a real product for thousands of shops.

**Features:**
- Multi-shop onboarding
- Shopkeeper referral system ("Dosto ko batao")
- Aggregated data insights
- Premium tier (advanced reminders, reports)
- Partnership with FMCG distributors for price data

---

## ⏱️ Rough Timeline

| Phase | Estimated Time | Depends On |
|---|---|---|
| Phase 1 | 2–3 weeks | WhatsApp API setup |
| Phase 2 | 2 weeks | Phase 1 validated |
| Phase 3 | 1 week | Phase 2 data available |
| Phase 4 | 3 weeks | Phase 3 history built |
| Phase 5 | Ongoing | Real users acquired |

---

## 🔑 Key Risks

| Risk | Mitigation |
|---|---|
| WhatsApp Business API approval delay | Start with Twilio sandbox for testing |
| Urdu voice transcription accuracy | Test early, fine-tune prompts |
| Shopkeeper stops using after day 3 | Make first interaction magical — instant value |
| Customer blocks reminder messages | Make reminder tone very polite, opt-out available |
| Privacy concerns (customer data) | Clear privacy explanation in onboarding |
