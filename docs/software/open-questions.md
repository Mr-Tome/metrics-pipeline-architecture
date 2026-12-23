# Open questions: software and Lab IT

**Track:** Software (SI service delivery). Questions for Lab IT. Each has an owner and a default. If the
question is not answered, the plan proceeds with the default.

L1 (server OS and accreditation baseline) is answered by the ISSM, so it is in the [Cyber Security package](../cyber/README.md) with the other security decisions. Hardware and
site questions (F, N, V) are in [Hardware open questions](../hardware/open-questions.md).

## Lab IT (L)

| ID | Question | Ask | Default if no answer | Answer |
|---|---|---|---|---|
| L2 | Does the lab already run Kubernetes? | Lab IT | | No. We bring our own (RKE2). |
| L3 | Python versions on analyst machines, and Windows or Linux? | Lab IT | | Many versions, mostly Windows, some Linux. Many use Anaconda. Client packages must cover Python 3.9 and newer (3.14, 3.15) on both. Analysts' answer (2026-12-17, not yet reviewed): Anaconda with Python 3.14.8 on Windows, Linux later. No one named a need for 3.9. They can install packages into their own site-packages. Tools: Jupyter Notebook 7.5.7, MATLAB R2026b (26.2.0.3386108), VS Code (some analysts, version not given), Spyder (some analysts use only Spyder and Notebook). |
| L6 | How do analysts get Python packages into the lab today (an internal conda or PyPI mirror, transfer media, something else)? Is the lab's Anaconda use licensed? (Anaconda's default channel needs a paid license for larger organizations.) | Lab IT | Our wheel folder (`analyst-tools-clients/`) | Open. If there is already a mirror, publish our pinned packages there instead of a wheel folder. The architecture's in-lab Nexus would become that mirror later. |
| L4 | Is MATLAB allowed to make HTTPS calls to an internal service? | Lab IT | Yes | |
