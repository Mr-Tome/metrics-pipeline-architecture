# 18. Analyst tools email to the ISSM and the CCB (draft)

**Track:** Cyber Security ([package index and decision register](README.md)).
**Status:** Draft, 2026-12-09. Not yet reviewed. Not sent.

Attach:

- the Analyst tools deployment view: `metrics_architecture.html`, Deployment tab, "Analyst tools (Proposed)",
  saved as a PDF or screenshot (the ISSM may not open HTML files)
- the phased software list, [16-phased-sbom.csv](16-phased-sbom.csv). The phase 2 rows are C1 to C9.

Before sending:

- check the C1 to C5 versions against upstream again (last checked 2026-11-14)
- decide whether to wait for answers on the phase 1 email ([17](17-issm-intro-email.md)) first

Like doc 17, the email uses no internal IDs. The table at the end maps each question to the decision register.

---

**Subject:** Next request for review: analysts calling SI from their own tools

Hi [ISSM name] and [CCB contact],

This is the next step after the SI chat page I sent over on [date of the first email]. I'm sending it now
so you can see it early. It won't go in until the chat page is approved and running.

**What changes for analysts**

With the chat page, analysts can only use SI in a browser. This step lets them call SI from the tools
they already use: Python, MATLAB, Jupyter, and VS Code. Excel and PowerShell may follow. A typical use is a
script that sends a test log to SI and gets back a summary.

**How it works** (see the attached deployment view)

- We give analysts a small library, labmetrics. We write it and the source is in our repository, so you
  can review all of it. Later it will also load lab data for the metrics pipeline.
- Requests go over the lab network to a second address on our servers, api.[lab-domain]. They reach the
  same gateway the chat page uses. Nothing new runs on the servers.
- Each analyst gets a personal key. The gateway checks the key on every request and logs the request.
  An admin can turn a key off at any time. We plan for keys to expire after 90 days and to have a request
  limit.
- Only the model can be reached at the new address. We will block the gateway's admin page and admin
  functions there.

**What gets installed on analyst PCs**

- labmetrics and the Python packages it needs, from the attached list. They come in our signed bundle
  and are scanned before it is sealed. They go into a separate Python environment, so they don't change
  anything an analyst already has installed. No internet is needed.
- For Jupyter: the Jupyter AI extension. For VS Code: the Continue extension, with its usage reporting
  turned off.
- MATLAB, Excel, and PowerShell are already in the lab. MATLAB only needs to make a web request to the new
  address.
- Analysts who install it can use an optional short guide and practice exercise, which we'll write.

**What's attached**

- The deployment view for this step.
- The phased software list. The new items are the phase 2 rows (C1 to C9).

**Questions**

1. May we open the second address (api.[lab-domain]) on our servers, limited to the model?
2. May analysts install labmetrics and the listed packages on their PCs, or should Lab IT install them?
   Does each package need its own CCB approval, or can the list be approved as one change?
3. How should personal keys be handed to analysts (in person, or an approved secure message)? Are a
   90-day expiry and a request limit acceptable?
4. What should the request log keep (the questions and answers?), and for how long? This is the same
   question as for the chat page, and one answer can cover both.

I'd be glad to walk through it at the same meeting as the chat page, or separately.

Thanks,
[your name]
[phone / email]

---

## Question map (not part of the email)

| Email question | Decision register |
|---|---|
| 1 | S28 (and finding R19 in [15](15-security-review.md)) |
| 2 | S29 (and finding R4) |
| 3 | S23 (and findings R18, R28) |
| 4 | S26 |

Not asked: L4 (MATLAB web requests) and L6 (how packages reach analysts today) are Lab IT questions in
[Software open questions](../software/open-questions.md).
