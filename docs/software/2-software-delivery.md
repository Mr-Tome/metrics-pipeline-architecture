# 2. Software delivery: pulling, moving, and installing

**Track:** Software (building, moving, and installing the SI service). Security decisions are in the [Cyber Security package](../cyber/README.md).

**Status:** Changed 2026-12-11: which account runs each install step (section 4), and the build needs no sudo.
Changed 2026-12-18: Spyder setup row, Notebook 7 sidebar, Python 3.10 to 3.14; review applied, then the Spyder
row rewritten for the console-only proposal (S31), not yet reviewed.

This follows the **Delivery** view in [`program_views.html`](../../program_views.html):

1. A connected build environment pulls everything.
2. It packs everything into one sealed release bundle.
3. The build workstation rehearses the install from the bundle in an offline VM ([Prototype plan](1-prototype-plan.md), P1).
   There is no staging server.
4. After the rehearsal passes, the same bundle moves to the lab by the approved media process.

The scripts are in [`delivery/`](../../delivery) and [`validate/`](../../validate).

## 1. What the bundle contains

| Folder | Contents | Script |
|---|---|---|
| `rke2/` | RKE2 Kubernetes air-gap images, binaries, installer, and local-path storage (as image tarballs) | `10-pull-rke2.sh` |
| `zarf/` | Zarf CLI and init package (in-cluster registry, image agent) | `15-pull-zarf.sh` |
| `package/` | One Zarf package with every chart and image: GPU Operator, CloudNativePG + PostgreSQL, vLLM, LiteLLM, Open WebUI, Whisper, Text Embeddings Inference, Apache Tika (text extraction and OCR). Includes SBOMs and `IMAGES.txt`. | `20-build-zarf-package.sh` |
| `models/` | gpt-oss-120b (safetensors only); `si/faster-whisper-large-v3`, our own CTranslate2 conversion of OpenAI's whisper-large-v3 (header-checked `model.bin`); IBM granite-embedding-278m-multilingual (document upload); the tiktoken vocabulary gpt-oss needs offline; SHA256SUMS per model. Models follow the USA-only rule read as the whole lineage (S22); `models.txt` keeps the earlier picks as comments. | `30-pull-models.sh` |
| `os-packages/` | OS packages the nodes need (SELinux policies, rsync, the driver build tools, DCGM) with every dependency, as a local package repository, plus the four publishers' signing keys. We assume the lab has no mirror (L1, S11). | `35-pull-os-packages.sh` |
| `scanner/` | Trivy and its vulnerability databases | `40-pull-vuln-db.sh` |
| `scanner/reports/` | Vulnerability report for every packaged image, `SUMMARY.txt` (counts by severity), `IMAGE-DIGESTS.txt` | `45-scan-images.sh` |
| `analyst-tools-clients/` | **Later phase only, left out unless `WITH_CLIENTS=1`.** Python wheels (Linux and Windows, Python 3.9 to 3.15; see `analyst-tools-clients/SUPPORT.txt`) for Jupyter AI and the OpenAI client; the Continue VS Code extension | `50-pull-client-tools.sh` |
| `nvidia-driver/` | NVIDIA data center driver installer | `60-pull-nvidia-driver.sh` |
| `intake/` | `verify.sh` and `deploy.sh`, shipped with the bundle | `90-seal.sh` |
| `SHA256SUMS` + `.sig` / `.asc` | Checksum of every file, signed. `verify.sh` refuses an unsigned bundle. | `90-seal.sh` |
| `MANIFEST.txt`, `VERSIONS.env`, `MODELS.txt`, `SOURCE_COMMIT` | Exactly what is inside and where it came from | all |

Expected size: roughly 120 to 200 GB. The model is about 65 GB and the images are most of the rest.

## 2. Build workstation setup (once)

Use a Linux x86_64 machine on the unclassified side with internet access and 500 GB free. Install:

| Tool | Why | Install |
|---|---|---|
| curl, jq, tar, sha256sum, python3 + PyYAML, pip | basics | OS packages (`python3-yaml`) |
| skopeo | image checks, storage image tarballs | OS package |
| helm | chart rendering | https://helm.sh/docs/intro/install/ |
| Hugging Face CLI (`hf`) | model download | `pipx install 'huggingface_hub[cli]'` |
| cosign or gpg | signing (optional) | OS package or sigstore release |

Zarf and Trivy are downloaded by the scripts.

**Or skip the tool installs:** `build-in-container.sh` runs the whole pull inside a pinned Rocky 9.9 container
(`build-container/Containerfile`), so the host needs only podman. Run it from your own account, without
`sudo`: podman runs the container rootless, and the output belongs to your account. `sudo` is needed once, to
install podman and to give your account the output folder. Staging uses this ([Staging runbook](4-staging-runbook.md)). Step 35 needs an EL9 system with `dnf`, so it only runs in the
container or on a Rocky/RHEL 9 workstation. To pull the driver build tools for a known lab kernel, set
`OS_KERNEL` (for example `OS_KERNEL=5.14.0-611.5.1.el9_7.x86_64`).

Set credentials as environment variables. Never put them in files in this repo:

```bash
export HF_TOKEN=...            # Hugging Face read token (optional, avoids rate limits)
export REGISTRY1_USER=...      # Platform One, once Iron Bank images are added
export REGISTRY1_TOKEN=...
```

## 3. Pull a release

```bash
cd delivery
./01-check-latest.sh          # compare pins with upstream; edit versions.env, then commit it
COSIGN_KEY=~/keys/cosign.key ./pull-all.sh     # full bundle into delivery/out/<release>-<date>/ (or GPG_KEY=<id>)
```

Sealing needs a signing key and a clean `delivery/` (everything committed), so `SOURCE_COMMIT` says exactly
what built the bundle. Read `scanner/reports/SUMMARY.txt` before the bundle leaves the build workstation.

Useful variations:

```bash
BUNDLE_DIR=/mnt/xfer/si-2026-11 ./pull-all.sh    # write straight to the transfer drive
SKIP="30" ./pull-all.sh                         # skip the model (already pulled)
COSIGN_KEY=~/keys/cosign.key ./90-seal.sh        # re-seal only
```

Every step can be re-run. Downloads resume, and files already present are skipped. If any step
fails, fix it and run `pull-all.sh` again.

**Before the first real pull:** the pins in `versions.env` were set from known releases and are older
than the pull date. Run `./01-check-latest.sh`, bump each line to a current release, and commit. For the
RTX PRO 6000, check that the driver branch and GPU Operator release list Blackwell RTX PRO support.

**Transfer media:** the Hugging Face cache layout uses symbolic links. Format the transfer drive ext4 or
XFS, or tar the bundle first (`tar -cf bundle.tar -C out <bundle>`). exFAT and NTFS drop the links.

## 4. Install in the lab

On the receiving side, from the bundle:

```bash
./intake/verify.sh /path/to/bundle                     # must print PASS
```

Then the steps below ([`delivery/intake/deploy.sh`](../../delivery/intake/deploy.sh) has the full list). The
script has two kinds of steps:

- **Host steps** change the machine: packages, services, files under `/etc` and `/var/lib`, and SELinux
  settings. Each one runs with `sudo` from the admin's own account, and refuses to run without it. No root
  login or root shell.
- **Cluster steps** only talk to Kubernetes. They run without `sudo`, from a named admin account given cluster
  access with `sudo ./intake/deploy.sh admin-access`.

| Where | Runs with | Command |
|---|---|---|
| svc01 | sudo | `sudo ./intake/deploy.sh server-init` (prints the join token) |
| svc02, svc03 | sudo | `sudo ./intake/deploy.sh server-join <svc01-ip>` (asks for the token; or `RKE2_TOKEN_FILE=<file>`) |
| gpu01 | sudo | `sudo ./intake/deploy.sh agent-join <svc01-ip>` (same) |
| gpu01 | sudo | `sudo ./intake/deploy.sh driver`, then `sudo ./intake/deploy.sh models` |
| svc01 | sudo | `sudo ./intake/deploy.sh admin-access <admin account>` (copies the cluster admin file to that account) |
| svc01 | admin account, no sudo | `./intake/deploy.sh platform` |
| svc01 | admin account, no sudo | `./intake/deploy.sh apps --chat-host chat.<lab-domain> --tls-cert si.crt --tls-key si.key` (3 language model copies by default; `--llm-gpus N` to change) |
| svc01 | admin account, no sudo | `./intake/deploy.sh gateway-key` |
| svc01 | admin account, no sudo | `./intake/deploy.sh status` |

The admin account's copy of the cluster admin file is full cluster admin (KC8 in
[14](../cyber/14-key-and-certificate-inventory.md)). The split limits `sudo` to the steps that change a
machine and ties every step to a named account. It does not give that account less power. Whether the lab uses it, and
who may hold the copy, is for Cyber to decide (S24 and S30 in the [decision register](../cyber/README.md#decision-register)).
If the answer is "root only", the same steps run as root with no change to the script.

gpu01's four GPUs run three copies of the language model and one Whisper. The embedding model for document upload runs on gpu01's CPUs; text extraction and OCR (Tika) run on the service nodes. An update replaces one model
copy at a time, so two keep serving users.

The rehearsal VM on the build workstation runs every step on one node, skips `driver`, and uses
`apps --rehearsal`: one PostgreSQL instance, no Whisper, and 0 model copies, since the VM has no GPU. The embedding model runs on CPU, so document upload can be tested there.
A single-GPU test machine, if one is added later, uses `apps --single-node` (one model copy).
The three staging VMs (no GPU) use `apps --staging`: three PostgreSQL instances, 0 model copies, no Whisper,
plus the separate staging add-on ([Staging runbook](4-staging-runbook.md)).

OS packages: run `sudo ./deploy.sh os-packages` on every node first (`--gpu` on gpu01). It installs from the
bundle's `os-packages/` with every other repository off, so it works with no lab mirror. The driver build
needs kernel-devel for the exact running kernel; the step stops if the bundle does not have it.

## 5. Connecting users

Phase 1 is the chat page only. Analysts open `https://chat.<lab-domain>/` in a browser and sign in.
Nothing is installed on their machines, and there is no API address for their own tools.

`https://chat.<lab-domain>/`. The first account created becomes the admin, so the installer creates it right after `apps`. Voice input goes to Whisper through the gateway. **Document upload:** attach a file with the paperclip. By default the chat page finds the pieces of the file that match the question (good for long documents and several files). Click the attached file and choose "Using Entire Document" to send all of it instead (best for "summarize this" on a document under about 40,000 words). Up to 50 MB per file. Scanned PDFs are read with OCR, which takes minutes for a long scan. Spreadsheets and CSVs work poorly in the chat page; they wait for the later analyst tools.

### Later phase: analyst tools (not in phase 1)

Jupyter, VS Code, Spyder, MATLAB, and Python scripts would reach the gateway API at `https://api.<lab-domain>/v1`
with a personal key per analyst. The scripts can already do this, but it stays off in phase 1 (SI Chat feature):
`apps` without `--api-host` exposes no API address, and `pull-all.sh` leaves out `analyst-tools-clients/` unless
`WITH_CLIENTS=1` is set. Setting `WITH_CLIENTS=1` is a separate feature, so will require a decision for the ISSM
(the gateway API and per-user keys are
listed in the [Cyber Security package](../cyber/README.md)). Each user would get their own key:

```bash
./intake/deploy.sh user-key jsmith
```

| Tool | Setup |
|---|---|
| Jupyter | `pip install --no-index --find-links analyst-tools-clients/wheels-linux jupyter-ai langchain-openai` (Windows: `wheels-windows`). `analyst-tools-clients/SUPPORT.txt` lists the Python versions covered (3.10 to 3.14 in full; a newer Python may get the OpenAI client only). The chat sidebar needs JupyterLab 4 or Notebook 7.2 or newer (analysts use Notebook 7.5.7; View, Left sidebar, Show Jupyter AI Chat). On anything else (JupyterLab 3, Notebook 6 or older, VS Code notebooks), install `jupyter-ai-magics` instead of `jupyter-ai` and use the `%%ai` magic. In the Jupyter AI settings, choose an OpenAI-compatible provider, base URL `https://api.<lab-domain>/v1`, model `gpt-oss-120b`, and the user's key. **Anaconda users:** don't install into `base` or a working environment, because pip can replace packages conda installed. From the Anaconda Prompt: `python -m venv --system-site-packages si-env`, activate it (`si-env\Scripts\activate`, or `source si-env/bin/activate` on Linux), then the `pip install` above. Their existing libraries stay visible; ours install only into `si-env`. |
| VS Code | Extensions, then "Install from VSIX", then `analyst-tools-clients/continue-*.vsix`. Add a model with provider `openai`, `apiBase: https://api.<lab-domain>/v1`, model `gpt-oss-120b`, and the user's key. Set `allowAnonymousTelemetry: false` in the Continue config. |
| Spyder | Console (proposed): in Preferences, Python interpreter, pick `si-env`'s Python (from the Jupyter row), then `%load_ext jupyter_ai_magics` and `%%ai`. Nothing else to install. Chat pane (C10), only if the ISSM allows it (S31): from the Anaconda Prompt, in the environment Spyder runs from, `pip install --no-index --no-deps --find-links analyst-tools-clients/spyder spyder-ai-chat`. `--no-deps` matters: the plugin needs only Spyder (6.1 or newer), so pip changes no package conda installed. Restart Spyder, open the AI Chat pane, choose the custom OpenAI-compatible provider, base URL `https://api.<lab-domain>/v1`, model `gpt-oss-120b`, and the user's key. Which tools stay on depends on the S31 answer. Leave inline suggestions off: they need a different model (later). |
| MATLAB | See below. |
| Python scripts | `from openai import OpenAI; c = OpenAI(base_url="https://api.<lab-domain>/v1", api_key="sk-...")` |

MATLAB (no toolbox needed):

```matlab
opts = weboptions("HeaderFields", ["Authorization", "Bearer " + getenv("LAB_AI_KEY")], ...
                  "MediaType", "application/json", "Timeout", 120);
body = struct("model", "gpt-oss-120b", ...
              "messages", {{struct("role", "user", "content", "Explain this test log line: ...")}});
r = webwrite("https://api.<lab-domain>/v1/chat/completions", body, opts);
disp(r.choices(1).message.content)
```

## 6. What this phase leaves for later (and keeps)

| Later | How it builds on this |
|---|---|
| Big Bang (Harbor, GitLab, Argo CD, Keycloak, monitoring) | Installs onto the same RKE2 cluster. Harbor replaces the Zarf registry as the long-term registry. LiteLLM and Open WebUI move to Keycloak sign-in. |
| Iron Bank images | Swap image references in `versions.env` to `registry1.dso.mil/...` where Iron Bank has them. The scripts don't change. |
| Better document search | Add a reranker (IBM `granite-embedding-reranker-english-r2`, M9 in [13](../cyber/13-model-bom.md)) and turn on hybrid search, and move the embedding model to a GPU slice if indexing is slow ([Sandbox bring-up plan](3-sandbox-bringup-plan.md), W20). PostgreSQL already has pgvector for when the chat page's vectors move there. |
| Renovate | Points at `delivery/versions.env` to open update merge requests. |
| Metrics pipeline | Runs on the same platform. See `metrics_architecture.html`. |
| Typed decision model (Cloudflare Clef, https://huggingface.co/Cloudflare/clef) | **Deferred to a future phase (decided 2026-10-30).** Its base model (Qwen, China) fails the USA-only rule (S22). The Tech stack names it for the typed decision API. It is a 27B model (about 55 GB, Apache 2.0) that needs its own GPU, so gpu01 would run 2 gpt-oss copies instead of 3 (`--llm-gpus 2`). Open before adding it: SGLang support for the RTX PRO 6000 (tested only on H200), routing `/v1/systemone` through the gateway with per-user keys and logging, ISSM review of the model's `joint_schema_model.py` code file, and model-origin approval (Qwen base). No hardware change. |
