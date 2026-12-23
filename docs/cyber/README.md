# Cyber Security review package

**Track:** Cyber Security. This folder is the one place for everything the ISSM and the Cyber Security team are
asked to review or decide. Hardware, facility, and network work is in [`../hardware/`](../hardware), and building
and installing the software is in [`../software/`](../software). Those folders link here when they depend on a
security decision. Security decisions are not tracked anywhere else.

**Status:** Draft, 2026-11-14. First provision. Changed 2026-12-11: S30 added, S24 and the count of findings
updated; not yet reviewed.

**Phase 1 scope:** analysts use SI through the chat page in a browser. There is no API address for their own
tools and no analyst API keys. Jupyter, VS Code, and MATLAB access is a later phase; items that only apply to it
are marked "later phase".

## How to read this package

We are listing **everything we want to bring into the lab, including the alternatives we are still choosing
between**, with the facts Cyber needs to judge each one. Cyber decides what is allowed. Where we have a
recommendation or a proposed control, we say so, but we have not left anything off the list because we expected
it to be refused.

| Document | What it covers |
|---|---|
| [12 Software BOM](12-software-bom.md) ([CSV](12-software-bom.csv)) | Every piece of software: version, supplier, license, how it arrives, outbound connections and how they are switched off |
| [13 Model BOM](13-model-bom.md) | Every model and model data file: publisher, country of origin, commit, license, file format, size, how it is checked, and the models that ride inside container images |
| [14 Key and certificate inventory](14-key-and-certificate-inventory.md) | Every key, password, token, and certificate: what it protects, who creates and holds it, when it expires, what to do if it leaks |
| [15 Security review](15-security-review.md) | Our own review of the plan before meeting the ISSM: 34 findings, each with how it could be misused, the fix, and when |
| [16 Phased software list](16-phased-sbom.md) ([CSV](16-phased-sbom.csv)) | Everything by phase (0 to 4), each with the exact link it is downloaded from. Links checked 2026-11-14. **The phase 1 part was sent to the ISSM**; later phases are still draft |
| [17 First email to the ISSM](17-issm-intro-email.md) | **Sent** with the phase 1 list: goals, quick questions (hardware entry, OS, media), then the detailed questions. Record answers in the decision register |
| [18 Analyst tools email](18-analyst-tools-email.md) | **Draft.** To the ISSM and the CCB: the phase 2 overview, with the deployment view and the software list attached |
| Decision register (below) | Every question for the ISSM and Cyber, and what each answer affects |
| Not yet covered (below) | Content that is not software, a model, or a key |

## Decision register

**Affects** says which part of the work waits on the answer: **HW** (hardware purchase or install),
**SW** (software build and install), **Models**, or **Process** (how releases move and are signed). **Whose call**
says who decides: the ISSM or Cyber, the program, or us (listed so Cyber can approve either option).

### Lab entry, accreditation, and process

| ID | Decision needed | Affects | Whose call | Default if no answer | Answer |
|---|---|---|---|---|---|
| S1 | What is the approved process to bring hardware in? | HW | ISSM | | |
| S2 | May new lab hardware be burned in on the unclassified side before it enters (then wiped)? | HW | ISSM | No; burn in inside the lab | |
| S3 | Approved transfer media type, and how long a transfer takes | Process | ISSM | Encrypted SSD, 1 week turnaround | |
| S4 | Is Secure Boot required on servers? It changes how the NVIDIA driver is installed: the kernel module must be signed with a key enrolled on each server. | HW, SW | ISSM | Off | |
| S6 | Are upstream (non-Iron Bank) container images allowed in the lab for phase 1? Iron Bank images can be swapped in where they exist without changing the scripts. | SW | ISSM | Iron Bank where available, upstream otherwise | |
| S7 | Where may the staging server live? | HW | Program | | No staging server hardware (decided 2026-10-30). **Since 2026-11-22:** staging is three existing RHEL 9 VMs on our side (not in the lab), with internet. They build each bundle in a container, then install it with outbound traffic blocked and logged. The CPU stand-in model used there never goes into the lab bundle. See [Staging runbook](../software/4-staging-runbook.md). |
| S8 | First switch setup needs a serial console. **Our plan, no laptop:** the rack console (con01, StarTech RKCONS1701, a 17-inch screen and keyboard drawer) plugs into svc01 over VGA and USB. A USB-to-RJ45 console cable (in the setup kit) runs from svc01 to the switch's console port, and the switch is set up from a terminal on svc01. May we connect that USB serial cable to svc01? | HW | ISSM | Yes | |
| L1 | Does accreditation require a specific server OS (for example RHEL 9 with STIG)? Is there a package mirror? Asked in the quote email ([Servers quote](../hardware/records/quote-servers-and-gpus.md), question 6). | HW, SW | ISSM, Lab IT | Rocky Linux 9 (free); RHEL 9 if required, at about $1,400 per server per year | Our choice unless accreditation says otherwise. The NVIDIA driver is built against the OS kernel, and RHEL needs paid subscriptions (not in the hardware budget). |
| S10 | Bundle signing: cosign or GPG, who holds the signing key, and how the public key reaches the lab ([Sandbox bring-up plan](../software/3-sandbox-bringup-plan.md), W5) | Process | ISSM | GPG (the OS already has `gpg`; `cosign` is not in the lab today and would have to be added) | |
| S11 | OS packages the driver build needs: gcc, kernel-devel, dkms (from EPEL, not base Rocky/RHEL), SELinux policy packages ([Sandbox bring-up plan](../software/3-sandbox-bringup-plan.md), W3) | SW | ISSM, Lab IT | Lab mirror with EPEL allowed; otherwise we add these RPMs to the bundle | Until Lab IT answers, we assume no mirror (2026-11-22): the bundle carries the packages in `delivery/os-packages.txt` **with their full dependency tree** (Rocky 9.9, EPEL 9, Rancher, NVIDIA; listed in the bundle's `os-packages/PACKAGES.txt`, every package signature-checked). That is many more packages than the five rows OS2 to OS5; Cyber may want the full list. |

### Software ([12](12-software-bom.md))

| ID | Decision needed | Affects | Whose call | Our recommendation | Answer |
|---|---|---|---|---|---|
| S12 | Speech-to-text. faster-whisper itself is maintained and its file format can't run code, so it is not the problem. The problem is the server around it. Options: **(a)** speaches (A4): no stable release since 2025-09-19. **(b)** whisper-asr-webservice (MIT, v1.10.0 in August 2026, runs faster-whisper): maintained, but its API isn't the OpenAI one, so the gateway and chat page can't call it without an adapter. **(c)** Our own small server: about 100 lines of Python around faster-whisper, with the OpenAI API, built into an image on the build side. Fully reviewable; we own its upkeep. **(d)** vLLM serving Whisper (M5 or M6): no new component, but no silence filtering. | SW, Models | Us (open); Cyber approves | Leaning faster-whisper. If so, (c) with weights we convert ourselves from OpenAI's files (S22). | |
| S13 | Chat page image, two options, both listed: **(a)** the standard Open WebUI image, or **(b)** the `slim` image ([13](13-model-bom.md), section 2). | SW, Models | Us (open); Cyber approves either | Open | Standard for now (2026-11-22). It carries three small models we don't use (E1 to E3); whether the USA-only rule reaches models inside an image is for Cyber (S22). |
| S14 | Licenses to note: NVIDIA's proprietary user-space driver and the CUDA EULA (G1, A1), Open WebUI's branding clause (A3), LiteLLM's `enterprise/` code present but unused (A2), gpt-oss usage policy (M1) | SW, Models | Legal or program, if required | | |
| S15 | `rke2-security-responder` ships with RKE2 and appears to report the cluster version to SUSE. What it contacts, and whether we turn it off. | SW | Us, for Cyber's information | Turn it off if it calls out. The sandbox network tripwire will show whether it tries. | |
| S16 | Known security shortcuts already tracked: no network policies yet (W8), local accounts and API keys until single sign-on (W9; local accounts are more to maintain and can be tracked as a POAM item until Keycloak connects to the lab's existing login in a future phase), what the audit log records (W10), no CIS hardening profile yet (W11) | SW | Cyber | See [Sandbox bring-up plan](../software/3-sandbox-bringup-plan.md), section 7 | |
| S17 | **For information.** Ingress is Traefik (K4), which ships inside RKE2. ingress-nginx was retired upstream in March 2026 and removed from RKE2 1.37. | SW | | No new supplier | |
| S18 | **For information.** NVIDIA driver branch: we plan R620 (long-term support to September 2029). Until a GPU Operator release lists R620, the pin stays on R580 (long-term support to June 2028). | SW | Us | R620 | |
| S19 | **For information.** First full scan results come with the first real pull. `SUMMARY.txt` goes to Cyber before the bundle is sealed. | SW | | | |

### Keys, accounts, and data ([14](14-key-and-certificate-inventory.md), [15](15-security-review.md))

| ID | Decision needed | Affects | Whose call | Our proposal | Answer |
|---|---|---|---|---|---|
| S23 | How long keys last (gateway master key, chat page's gateway key, TLS certificate), and, for the later analyst-tools phase, how user API keys are handed out | Process | ISSM | Master and chat page keys 6 months, TLS per lab CA. Later phase: user keys 90 days with a request limit, put on the analyst's PC by an admin (option b). Options ([18](18-analyst-tools-email.md), question 3): **(a)** in person, typed in. **(b)** admin puts a key file on the PC with the lab's remote admin tool, readable only by the analyst. **(c)** per-user NFS folder, deleted after setup. **(d1)** self-service on the gateway (LiteLLM) web page: analysts get the internal user role and sign in with a password from an invite link; limits on self-made keys (duration, request rate) are set as upper bounds. Needs the gateway page and its key API opened to analysts, which R19 blocks today. Sign-in through the lab's identity service (SSO) is free for up to 5 users, then needs a LiteLLM Enterprise license. **(d2)** self-service on the chat page (Open WebUI): admin turns on API keys for a group, each analyst makes one key in their settings. The tools then call the chat page, not the gateway's API address. These keys don't expire on their own (the 90-day plan doesn't hold) and the admin can revoke them. **(e)** removable media. **(f)** the lab's secure messaging (for example Mattermost), if it has one; the email asks. (d1), (d2), and (e) are left out of the email. Checked against the upstream docs 2026-12-14 (not pinned to our versions; recheck on the versions in `delivery/versions.env` before choosing). Nothing is built for (d1) or (d2). | |
| S24 | Who may hold cluster admin (root on svc01-03, or a named account given a copy of the cluster admin file, S30). Either can read every secret, every chat, and every log. | Process | ISSM, Program | Two named admins. Later, personal accounts through single sign-on. | |
| S25 | Must data on the server disks be encrypted at rest (chat history, uploads, databases, models)? | HW, SW | ISSM | Encrypted data disks if required. Decide before install: it is hard to add later. | |
| S26 | What the audit log must contain (prompts and responses?), how long it is kept, and where it goes so admins can't change it (W10) | SW | ISSM | Options ([18](18-analyst-tools-email.md), question 4): **(1)** metadata only (who, when, model, size, result), no text. **(2)** metadata, plus prompts and responses for a short window (for example 30 days), then metadata only. **(3)** full prompts and responses, kept for the lab's audit retention period. **(4)** metadata plus a hash of the text; needs custom work; left out of the email. Proposal: (3), or (2) if keeping the text that long is a concern. Copy to the lab's log service if there is one. | |
| S27 | RKE2 says to turn firewalld off on its nodes (it conflicts with RKE2's Canal network). A STIG baseline normally requires a host firewall. Turn it off on the cluster nodes, or keep it on with RKE2's ports opened? | SW | ISSM | Off on the nodes, with the switch and network policies (W8) as the boundary. `deploy.sh` stops if firewalld is running unless `ALLOW_FIREWALLD=1`. | |
| S30 | Which account runs each install step ([15](15-security-review.md), R34). `deploy.sh` now has host steps (packages, RKE2, driver, models, SELinux settings), which need `sudo` and refuse to run without it, and cluster steps (platform, apps, keys, status), which only talk to Kubernetes and need no `sudo`. Built 2026-12-11, not yet rehearsed in staging. Options: **(a)** everything as root, as before. Still works with no change. **(b)** Host steps through `sudo`, one command at a time, from the admin's own account; cluster steps from that named account that root gives a copy of the cluster admin file (KC8) with `deploy.sh admin-access`. No root login or root SSH. **(c)** As (b), with `sudo` rules that allow only `deploy.sh`'s host steps, not a root shell or any other command. This is the closest to least privilege. This only holds if that account can't change the bundle's files, because the host steps run them as root. **(d)** Cluster steps under a narrower Kubernetes role instead of full cluster admin. Not possible for `platform` and `apps`, which install cluster-wide parts (storage class, Zarf's image agent, the GPU Operator). Possible later for `status` and the key steps. In (b) and (c) the admin account is still full cluster admin, which can start a privileged pod and so act as root on any node. What changes is that `sudo` covers only the steps that change a machine, and every command is tied to a named account in the `sudo` and audit logs. | SW, Process | ISSM | (b), and (c) if the lab's `sudo` policy allows it | |

### Analyst tools (phase 2, [18](18-analyst-tools-email.md))

| ID | Decision needed | Affects | Whose call | Our proposal | Answer |
|---|---|---|---|---|---|
| S28 | May we open a second address on our cluster (api.&lt;lab-domain&gt;) so analysts' tools can call SI? | SW | ISSM, CCB | Yes, limited to the model paths. The gateway's admin page and admin API are blocked there (R19). | |
| S29 | Installing on analyst PCs: labmetrics and the Python packages C1 to C4 (into a separate Python environment, from the bundle's wheel folder), the Continue VS Code extension (C5), and, only if S31 allows it, the Spyder chat pane (C10, into the environment Spyder runs from, with no dependencies). Who installs them, and is one CCB change enough for the whole list? | SW, Process | ISSM, CCB | Analysts install from the bundle with a one-page guide; one change for the list. Packages scanned before the bundle is sealed (R4). | |
| S31 | The Spyder chat pane (C10) has agent tools: it can run Python, install packages with pip, run git, write and delete files, search the web, and make web requests to any address the analyst's PC can reach, such as internal Confluence or JIRA pages that need no login. It asks before any tool that changes something. Each tool can be turned off, but the settings are in the analyst's own profile, so the analyst can turn them back on; we can't lock them. Added 2026-12-18, options rewritten after review the same day; not yet reviewed. Options: **(a)** allow the tools as they ship. **(b)** Our default settings turn off pip, git, file writes, web search, and web requests. Analysts can turn them back on, so this is a rule of behavior, not a technical control. **(c)** Our own copy of the plugin with those tools removed from the code. Enforced, but we redo it for every plugin update (16 releases in 2026). **(d)** No chat pane: Spyder users use the `%%ai` console magic, scripts, and the chat page. | SW | ISSM | (d) for now. It is the only option that is both enforced and needs no upkeep. The chat pane can come back as a separate change under (b) or (c). | |

### Models ([13](13-model-bom.md))

| ID | Decision needed | Affects | Whose call | Our recommendation | Answer |
|---|---|---|---|---|---|
| S5 | Is there an approved model list? Approve each requested model in [13](13-model-bom.md), sections 1 and 3: gpt-oss-120b, the speech models, the embedding models, the reranker. All must also meet the USA-only rule (S22). | Models | Program, ISSM | | |
| S20 | **Which model file formats are allowed.** See [13](13-model-bom.md), section 4 for why the line matters. Options: **(a)** formats that cannot run code when loaded (safetensors, CTranslate2), **(b)** safetensors only, **(c)** also pickle-format files, with scanning and restricted loading. | Models | ISSM | (a). The line that matters is whether loading a file can run code, not the file extension. | |
| S21 | Controls for model files: refuse `.py` files at pull, and scan container images for model files that bypass the model intake | Models | Cyber | Add both | |
| S22 | **Program rule (2026-11-13): models must be made in the USA.** Does the rule cover only the publisher, or the whole lineage (the base model and who converted it)? It changes M2, M3, and the chat page image ([13](13-model-bom.md), section 1a). | Models | Program, ISSM | Whole lineage (the stricter reading) | Rule decided; scope open. **Working assumption (2026-11-22):** whole lineage for the models we deliver. The bundle now pulls M11 (our conversion of OpenAI's whisper-large-v3) and M10 (IBM granite-embedding) instead of M2 and M3. Both were already on the list sent to the ISSM as options. |
| S9 | Future phase: may a typed decision model (Cloudflare Clef, Qwen3.8-27B base, Apache 2.0) run in the lab? It ships a Python code file that runs at load time, and it needs its own model server (SGLang) and gateway route. | Models, SW | ISSM, Program | Deferred; not in phase 1 | Deferred 2026-10-30. Also ruled out by the USA-only rule (S22): its base model, Qwen, is from Alibaba (China). |

IDs are never reused. L5 (internet access) was removed on 2026-11-14: the lab has no internet, so it is not a question. S1 to S9, L1, and L5 came from the old open-questions list (now the hardware open questions), which now holds only
hardware questions ([Hardware open questions](../hardware/open-questions.md)) and Lab IT software questions
([Lab IT open questions](../software/open-questions.md)).

## Not yet covered: content that is not software, a model, or a key

| Content | Examples | Plan |
|---|---|---|
| **Keys and certificates** | Signing keys, CA, TLS, gateway keys, cluster credentials | Done: [14](14-key-and-certificate-inventory.md) |
| **Configuration** | Chart values, Kubernetes manifests, RKE2 config, the Zarf package definition | Ours are in this repository at the commit in each bundle's `SOURCE_COMMIT`. Settings made in the lab after install (chat page admin settings, gateway keys) are not recorded yet. |
| **Data files** | Trivy vulnerability databases, LiteLLM price list, tokenizer vocabularies | Listed in 12 and 13 |
| **Firmware** | BIOS, BMC, NIC, NVMe, GPU VBIOS, NX-OS | Listed in 12 (H1 to H4); versions recorded at the delivery check |
| **License and entitlement files** | NX-OS Essentials license, RHEL subscriptions if used | To list with the firmware |
| **Documents and training pages** | This repository's documents, the two training pages (HTML with JavaScript), vendor manuals | Decision needed: do they go into the lab at all? |
| **Test data** | Smoke-test audio and PDF files, load-test prompts, later the metrics pipeline's sample data | A dataset list when the pipeline arrives |
| **Data created in the lab** | Chat history, uploaded documents, document vectors, gateway logs | Not a BOM item. Cyber will want storage and retention rules ([Sandbox bring-up plan](../software/3-sandbox-bringup-plan.md), W10, W13). |
