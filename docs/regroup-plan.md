# Regrouping the app around the family coordinator

Decided on 24 Oct 2026. This replaces the patient app / family app split and the unused `CIRCLE_NAV` layout.

## Decisions

1. **Primary user.** The family coordinator: usually an adult child, comfortable with phones, who sets the app up and sits with the patient. Fah in the demo.
2. **Coordinator powers.** The coordinator acts on the patient's plan: plans and pays for the funeral, uploads documents, invites family, drafts wishes and books therapy. Only the patient approves wishes, makes the Living Will, writes messages to loved ones, and decides what family sees now or after the passing. The patient grants the coordinator role and can take it back.
3. **One app, three tabs.** Everyone gets the same tabs:
   - **Home.** The next step.
   - **Plan.** Wishes, the Living Will and the funeral, as three sections of one tab.
   - **Family.** Members and roles, documents and messages (LifeVault), and support for loved ones (therapy).

   Settings stays behind the profile button.
4. **Person switcher.** The top bar reads "Mom's plan ▾" and switches between the plans the person can act on, including their own. Every tab shows the chosen person's plan. The family-only screens go, and `CIRCLE_NAV` and its screens are deleted.
5. **Home is one checklist with an owner on each step.** Each step is tagged "You", the patient's name, or "Anyone". The first step not done is highlighted. A patient sees only their own steps first.
6. **"Mom's turn".** On a step only the patient can do, the coordinator either taps "Mom is with me", which asks for the patient's 4-digit PIN and opens a large-text screen that reads itself aloud, then returns; or taps "Send to Mom", which notifies the patient's own account.
7. **Starting as a coordinator.** Sign-up asks "Who are you planning for?" (myself, or a parent or relative). The coordinator can draft at once. Payment and sharing with other family wait until the patient joins, either on the coordinator's phone with their own PIN or with an invitation code on their own phone. Joining also confirms the coordinator.
8. **After the passing.** Home switches to an after-loss checklist: report the passing, the funeral already arranged, messages left behind, and support.
9. **Build order.** Each phase ends green before the next starts:
   1. App: three tabs, person switcher, `CIRCLE_NAV` deleted. Mock data.
   2. Server: coordinator proxy rules, with tests that patient-only actions refuse the coordinator.
   3. "Mom's turn": patient PIN and the large-text read-aloud screen.
   4. The after-loss Home.
   5. Demo people, `FEATURES.md`, screenshots in Thai and English.
10. **Out of scope.** The nine hidden screens stay as they are. Deleting the insurance code is a separate cleanup. The new copy needs a native Thai review.
