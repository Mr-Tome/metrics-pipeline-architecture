# 18. SI in Analyst tools email to the ISSM and the CCB

**Track:** Cyber Security ([package index and decision register](README.md)).
**Status:** Draft, 2026-12-09. Changed 2026-12-13: first text review applied. Changed 2026-12-14: options added to
questions 3 and 4. Changed 2026-12-15: (b) proposed for question 3; second text review applied. Not yet reviewed. Not sent.

Attach:

- the Analyst tools deployment view: `metrics_architecture.html`, Deployment tab, "Analyst tools (Proposed)",
  saved as a PDF or screenshot (the ISSM may not open HTML files)
- the phased software list, [16-phased-sbom.csv](16-phased-sbom.csv). The phase 2 rows are C1 to C9.

Before sending:

- C1 to C5 rechecked against upstream on 2026-12-13. C5 moved from Continue 2.1.0 (a pre-release) to 2.0.0, the
  latest stable release. C3 stays at openai 2.48.0, the newest release that supports Python 3.9. openai 2.49.0 and
  later need 3.10. Newer major versions exist for C1 to C3.
- Check with the analysts whether anyone still needs Python 3.9. If no one does, C3 can move to a newer openai
  release.
- decide whether to wait for answers on the phase 1 email ([17](17-issm-intro-email.md)) first

Like doc 17, the email uses no internal IDs. The table at the end maps each question to the decision register.

---

**Subject:** New Feature for CCB: analysts calling SI from their own tools

Hi ISSM,

This is the next feature after the SI Chat feature, SI in Tools. JD and I don't have intentions of deploying
this feature until after the Chat feature is approved and running as it has necessary prerequisites, but this
one will be the next important feature for the team.

**Feature overview**

With the Chat feature, analysts can only use SI in a browser. The SI in Tools feature lets analysts call SI
from the tools that are already in use: Python, MATLAB, Jupyter, and VS Code (Excel and PowerShell connectors
may be pursued in the future). A typical usage of SI in Tools is, "An analyst writes a script that sends a test
log to SI and gets back a summary."

**How it connects within the lab** (see the attached Deployment view)

- We give analysts a small, first-party library, called labmetrics. We write it and the source is open and
  will be in our repository, so you can review all of it. In the future phases, the labmetrics library will
  also load lab data for the metrics pipeline.
- Requests go over the lab network to a second address on the SI servers, api.[lab-domain]. These requests
  reach the same gateway that the Chat feature uses. This feature doesn't require a new data flow (other than
  the second address) and doesn't require new software to run on the servers.
- Each analyst will get a personal key. The gateway will check the key on every request and will log the
  request.
  An admin can turn a key off at any time. We plan for keys to expire after 90 days and to have a request
  limit.
- When SI is reached through tools, it's only reachable from this new address. Just as was true with the
  Chat feature, the gateway's admin page and admin functions won't be accessible from this new address.

**What gets installed on analyst PCs**

- labmetrics and its Python dependencies (found in the attached list). The labmetrics library creates
  generic functions that help call the underlying SI.
- For Jupyter: the Jupyter AI extension and for VS Code: the Continue extension.
- MATLAB, Excel, and PowerShell are already in the lab. MATLAB only needs to make a web request to the new
  address.

**What's attached**

- The deployment view for this feature.
- The SBOM that has been updated for the SI in Tools feature. The new items are the phase 2 rows (C1 to C9).

**Questions**

1. May we open the second address (api.[lab-domain]) on the SI servers?
2. May analysts install labmetrics and the listed packages on their PCs, or should Lab IT install them?
   Does each package need its own CCB approval, or can the list be approved as one change for this feature?
3. How should personal keys reach analysts? Does the lab have secure messaging, like Mattermost? If not,
   these are the options we see:
   a. An admin shows the key, in person, on screen or on paper, and the analyst types it in.
   b. An admin puts a key file on the analyst's PC, so that only that analyst can read the file.
   c. A file in an NFS folder that only that analyst can read. The analyst deletes it after setup.

   We propose (b). Are a 90-day expiry and a request limit acceptable?
4. What should the request log keep, and for how long? These are the options we see:
   a. Who, when, which model, the size of the request, and the result. Not the text.
   b. As (a), plus the questions and answers for a short time (for example 30 days). After that, (a) only.
   c. The full questions and answers, kept for the lab's audit retention period.

   We lean toward (c), or (b) if keeping the text that long is a concern. This is the same question as for
   the chat page, and one answer can cover both.

I'd be glad to walk through this feature in a similar way that we did with the Chat feature, or something different.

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
