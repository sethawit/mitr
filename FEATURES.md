# Mitr: what the app does today

Build 0.2.0+13 (commit 9df1671, 21 Oct 2026). The app is in Thai and English and runs on mock data (`assets/demo/snapshot.json`) until the backend reaches production.

Mitr helps a person with a serious illness plan ahead, and helps their family afterwards. Everything is grouped into three features: **My wishes**, **Funeral** and **Family**.

---

## 1. Getting in

| Screen | What it does |
|---|---|
| Welcome | The person chooses "For myself" or "For my family". They can also enter an invitation code, sign in, or browse first. In demo mode they can pick one of six ready-made people instead. |
| Sign up | Email, password and a security question. Agreeing to the terms and privacy policy is required. News from Mitr is optional. |
| Join as family | Invitation code from the patient, then the same sign-up. |
| Sign in / Forgot password | Email and password. A reset sends a 6-digit code that works for 10 minutes, then asks the security question. |
| Consent gate | Appears if the terms or privacy policy have changed since the person last agreed. |
| Guide ("How Mitr works") | Three swipeable cards, one per feature, with Skip, Next and Get started. It shows the first time someone reaches Home. They can reopen it from Home or Settings. |

## 2. Patient app

There are four tabs: **Home, My wishes, Funeral, Family**. The top bar has a notification bell and a profile button that opens Settings.

### Home: "Start here"

- A greeting, "One step at a time. No rush.", and a progress bar ("2 of 3 done").
- Three numbered steps, each with one button:
  1. **Say what you want.** Talk with Mitr, then make the Living Will. This step is done when every Living Will item in the plan is ticked.
  2. **Plan your funeral.** This step is done when the funeral order is confirmed.
  3. **Bring in your family.** This step is done when at least one family member has been invited.
- The first step that isn't done is highlighted and has the filled button. The button reads Start, Continue or Review depending on progress.
- Every five years a "Time to review your plan" banner appears.

### My wishes

**Talk to Mitr** (main button). A chat that follows what worries the person:

- They can type, or speak using on-device speech-to-text. Mitr can read its replies aloud. Both work in Thai and English.
- Worries about pain or unwanted treatment lead to the Living Will. Mitr explains it, opens the official e-Living Will site, and asks on their return whether they finished.
- Worries about loved ones lead to therapist matching.
- Questions about the funeral lead to funeral preferences.
- Mitr asks one question at a time, with quick-reply chips, and ends by building or renewing the person's plan.
- A note explains that Mitr gives general information, not medical or legal advice. "Start over" clears the chat but keeps any saved plan.

**Living Will.** This screen covers:
- What a Living Will is, under National Health Act 2007, section 12.
- Four key points, and the fact that it is about medical care, not property.
- A button that opens the official NHCO e-Living Will (sign-in with ThaiID).
- A reminder to tell the person responsible for you.
- An "I have made my e-Living Will" tick.

**Care and comfort.** The person's wishes, drafted by AI from the conversation or from their plan answers. They can edit them (one wish per line) and approve them. Once approved, family with access can see them.

**Healthcare rights.** Short guides to:
- How to check which scheme you are on.
- The Gold Card (30 baht scheme).
- Palliative care cover at hospital and at home.
- The old-age allowance by age.
- Rights at 60 and over, including funeral help for families in need.
- A note that rules change and should be checked with the agency.

**Your plan** (folded away). The checklist from the conversation, with items ticked as done. Each item opens the screen it belongs to.

### Funeral

1. **Preferences.** Faith or ceremony, the feel of the day, a song, food for guests (Thai, halal or vegetarian), flowers (white or colourful), coffin (plain or carved), the hospital to collect from, and a budget (low cost, standard or premium). Choosing low cost builds the cheapest matching package, and every item can still be changed.
2. **Choosing services.** Four groups: place of worship, coffin and body care, flowers, and food. Matching shops come first, then the nearest. Each shows its price and distance. A shop more than a set distance from the area is replaced with a nearby partner at a similar price, and the screen says so.
3. **Cost summary.** The total, then "Go to payment".
4. **Payment through 2C2P.** Card payment happens on 2C2P's secure page, so the app never sees the card number. PromptPay shows a QR code. The person can check the payment, reopen the 2C2P page or switch method. Once paid, the screen shows the date, the method and a reference. Changes after that go through the Mitr team.

### Family

- **Family card.** Shows how many have joined ("2 of 3 joined") and their names and relations. One button, "Invite family" or "Manage family", leads to:
  - **Family members.** Add someone, create an invitation code, and see whether each person has joined or is still waiting.
- **Documents and messages (LifeVault):**
  - **Files.** Upload, download and delete. Categories are identity, insurance, property, bank, medical and other.
  - **Policies, accounts and assets.** Records with a kind, provider, reference and instructions. Kinds include vehicle, investment and digital accounts.
  - **Messages to loved ones.** Written to chosen family members. Each is delivered on a set date or after the passing is verified.
  - **Sharing.** For each area (plan and wishes, documents, vault, funeral, therapy, tasks and so on) the patient decides whether family can see it now or only after the passing.
- **Support for loved ones (therapy):**
  - **Finding a therapist.** Say who the support is for (name, relation, age and concern), then filter by distance from a hospital, language, and a grief specialty. Results are licensed therapists, nearest first, with their licence number, clinic, distance and price.
  - **Booking.** Choose 1, 4 or 8 sessions. They can start now on chosen dates, or "start after I pass away". Payment goes through 2C2P.
  - **Status.** Each booking shows as not confirmed, booked, starts after passing, or started. Bookings that start after the passing begin when the family tells the team.

### Settings and the top bar

- **Settings.** Language (Thai or English), How Mitr works, Privacy and account, and sign out.
- **Privacy and account.** Consents for the terms, privacy policy, news, and sharing contact details with partners. Also data controls and signed-in devices.
- **Notifications.** A list. Tapping one opens the screen it is about.

## 3. Family member app

There are two tabs: **Home** and **Family**.

- **Choosing whose plan.** At the top of Home, a family member switches between "My family" and each patient who invited them.
- **The patient's plan**, showing only what the patient chose to share:
  - Their approved wishes, plus documents and messages.
  - The funeral venue and the body-care company, with area and phone. It also shows whether the patient has already paid, and that the patient arranged it with the team.
  - Therapy sessions the patient arranged for them.
- **"Tell our team the patient has passed away."** An optional note and a "needs urgent help" flag, then a confirmation. The team calls back to confirm before anything starts. Afterwards the card shows "The Mitr team is checking", followed by the after-passing steps and their progress.
- **After the passing:**
  - "Would you like someone to talk to?" asks the team to call about a therapist or support group.
  - Messages the patient left for them appear under "Messages for you".
- **Family tab.** The family members list.

## 4. Built in but hidden from navigation

Their code and routes still exist, so old notification links still open. Nothing in the tabs or on Home leads to them.

- **Protection.** Insurance policies, beneficiaries, a coverage analysis and a renewals calendar.
- **Insurance market.** Requests to insurers, with consent before contact details are shared.
- **Claims help.**
- **Goal screen.**
- **Family tasks.** Assign, take, set due dates and mark done.
- **Activity log.**
- **Remembrance.** A memorial page that can be shared by link after the passing is verified.
- **Support tab.**
- **The "Ask Mitr" assistant.**

## 5. Demo people (demo mode only)

| Person | Story |
|---|---|
| Mali | Planning ahead: Living Will, funeral and family. This is the main patient story. |
| Fah | Mali's daughter, who coordinates the family. |
| Namsai | Lost her mother and is claiming the life insurance. |
| Alex | Protects their family with policies, beneficiaries and a claim. This is an insurance story. |
| Ploy | Alex's spouse, who organises the family. |
| Prasert | Alex's father, with an insurance request waiting for his consent. |

The demo data is made up and needs no connection. Changes are forgotten when the app closes.

## 6. Known gaps after the scope-down

- **The welcome screen still pitches insurance.** It reads "Protect the people you love… Insurance, family sharing, claims help". "For myself" is described as "Your insurance, beneficiaries…". "Look around first" opens the insurance market. All three should be rewritten for the three-feature story.
- **Three demo people are insurance stories.** Alex, Ploy and Prasert, and also Namsai's claim, mostly lead to screens that are now hidden.
- **Payments are mocked.** Real 2C2P runs only once the backend is live.
- **The AI is a stand-in.** The chat and the AI-drafted wishes use the local mock engine until the backend's RAG is connected.
