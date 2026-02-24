# PRODUCT_SPEC.md — Udhaar Agent: Full Specification

---

## Product Name
**Hisaab** — *"Hisaab kitaab WhatsApp pr"*
(Working name — open to change)

---

## Phase 1 Goal
A WhatsApp agent that:
1. Logs udhaar by voice/text
2. Answers udhaar queries instantly
3. Tracks partial payments
4. **Automatically sends reminders to customers on WhatsApp**
5. Gives daily/weekly summaries

---

## Complete Conversation Flows

### Flow 1: Log New Udhaar
```
SHOPKEEPER: [voice/text] "Ahmed ne 500 ka saman liya udhaar par"

AGENT: "Samajh aaya ✅
        Customer: Ahmed
        Amount: ₨500
        Date: Aaj (20 Feb)
        Sahi hai? (haan / nahi)"

SHOPKEEPER: "haan"

AGENT: "✅ Ahmed ka ₨500 udhaar darj ho gaya.
        Ahmed ki total udhaar ab: ₨1,200"
```

---

### Flow 2: Query Udhaar
```
SHOPKEEPER: "Ahmed pr kitna baaki hai?"

AGENT: "Ahmed ka hisaab:
        📋 Total udhaar: ₨1,200
        ✅ Wapas kiya: ₨200
        ⏳ Baaki: ₨1,000
        📅 Purana: 22 din se pending"
```

---

### Flow 3: Log Payment
```
SHOPKEEPER: "Ahmed ne 300 rupay diye"

AGENT: "Samajh aaya:
        Ahmed ne ₨300 jama kiye.
        Baaki: ₨700
        Sahi hai? (haan / nahi)"

SHOPKEEPER: "haan"

AGENT: "✅ Darj ho gaya. Ahmed ka ₨700 baaki hai."
```

---

### Flow 4: Auto-Reminder (Agent Sends to Customer)
```
[Trigger: 7 days passed, no payment]

AGENT → sends to AHMED's WhatsApp:
"Assalam o Alaikum Ahmed bhai,
Kareem General Store ki taraf se yaad dahaani —
aapki ₨500 ki payment 7 din se pending hai.
Meherbani farmayen 🙏
— Kareem Store"

[Shopkeeper gets notification:]
AGENT → SHOPKEEPER:
"📨 Ahmed ko reminder bhej diya gaya. (7 din baad)"
```

---

### Flow 5: Full Udhaar List
```
SHOPKEEPER: "Kiska kiska udhaar hai?"

AGENT: "📋 Pending Udhaar List:

        1. Ahmed — ₨1,000 (22 din)
        2. Rehman — ₨500 (8 din)
        3. Bilal — ₨200 (2 din)
        4. Sara Bibi — ₨750 (15 din)

        Total: ₨2,450 pending
        4 customers"
```

---

### Flow 6: Customer Refuses / Abuses
```
[If customer replies rudely to reminder]

AGENT → SHOPKEEPER:
"⚠️ Ahmed ne jawab diya: 'Baad mein dunga'
Kya aap reminder rokna chahte hain ya agle hafte phir bhejein?"

SHOPKEEPER: "agle hafte bhejo"

AGENT: "Theek hai. Agle hafte reminder schedule ho gaya."
```

---

### Flow 7: Udhaar Score Query
```
SHOPKEEPER: "Ahmed ka record kaisa hai?"

AGENT: "Ahmed ka Hisaab Score: 4/10 ⚠️

        📊 Stats:
        - Total udhaar liya: ₨4,500 (6 mahinon mein)
        - Waqt pr diya: 2 baar
        - Dair se diya: 3 baar
        - Kabhi nahi diya: 1 baar

        💡 Suggestion: Ahmed ko zyada udhaar dene se pehle sochein."
```

---

### Flow 8: Shopkeeper Wants to Decline Udhaar Politely
```
SHOPKEEPER: "Aaj Ahmed maangne aaye, kya bolun?"

AGENT: "Yeh bol sakte hain:
        'Ahmed bhai, abhi credit system band hai humara,
        cash mein le lo. Meherbani.' 🙏

        Aur Ahmed ka balance yaad dilata hun:
        ₨1,000 pehle se baaki hai."
```

---

## Edge Cases to Handle

| Scenario | Agent Behavior |
|---|---|
| Same name (2 Ahmeds) | "Kaunsa Ahmed? Pehla wala (₨500) ya doosra (₨200)?" |
| Amount in words | "paanch so" → ₨500 |
| Shopkeeper says "nahi" at confirm | "Theek hai, dobara batao" |
| Voice note unclear | "Samajh nahi aaya, dobara bhejein?" |
| No customer phone number | Log udhaar but note: no auto-reminder possible |
| Customer already cleared | "Ahmed ka hisaab saaf hai ✅" |

---

## Reminder Logic

| Days Passed | Action |
|---|---|
| Day 7 | First gentle reminder |
| Day 14 | Second reminder (slightly firm) |
| Day 21 | Third reminder + notify shopkeeper |
| Day 30+ | Alert shopkeeper: "Yeh udhaar mushkil lag raha hai" |

Shopkeeper can:
- Stop reminders for a customer
- Set custom reminder schedule
- Mark as "forgiven" (maafi)

---

## Onboarding Flow (First Time User)

```
SHOPKEEPER sends "Hi" or "Salam"

AGENT:
"Assalam o Alaikum! 👋
Main aapka Hisaab assistant hun.

Main yeh kar sakta hun:
✅ Udhaar darj karna
✅ Udhaar yaad rakhna
✅ Customers ko reminder bhejana
✅ Hisaab batana

Pehle koi udhaar darj karein:
Misal: 'Ahmed ne 500 ka saman liya udhaar par'"
```

---

## What We Have NOT Built Yet (Next Phases)

### Phase 2: Inventory via Receipt Photo
- Shopkeeper sends photo of distributor bill
- Agent OCR reads it, confirms items + quantities + prices
- Stock automatically updated

### Phase 3: Daily Business Pulse
- End of day: "Aaj kitni sale hui?" (shopkeeper answers with total cash)
- Agent tracks daily cash flow + estimates profit

### Phase 4: Distributor Intelligence
- Agent tracks prices paid to each distributor over time
- Flags when prices increase beyond normal
- Compares distributors

---

## Success Metrics for Phase 1

| Metric | Target |
|---|---|
| Daily active voice logs | ≥ 3/day |
| Udhaar recovery rate | Improve by 20% over 30 days |
| Shopkeeper opens agent daily | Yes |
| Works without any explanation | Yes (first time use) |
| Brother still using after 2 weeks | Yes = we have product-market fit signal |
