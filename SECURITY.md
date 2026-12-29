# Reporting a security issue

Email [Marek Dudek](mailto:marek.dudek@gmail.com) privately. Include the
`sec-edgar-demo` version or commit, operating system, command, expected and
observed behavior, impact and a minimal synthetic example. For a display
problem, include the terminal name and describe the keys and output in
plain text. Keep raw terminal recordings and sensitive details out of
public issues and pull requests.

Remove identifying User-Agent values, contact details, local paths and
private request metadata from logs and reports. Replace private inputs
with invented values. The maintainer will review the impact and coordinate
disclosure with you.

## Offline and live modes

The default browser and `--summary` use the packaged Starbucks submissions
excerpt attributed in the [user guide](README.md). Neither needs an SEC
request or identification. Use a small synthetic filing to illustrate
unexpected rendering or a decoding error.

Only `--live CIK` requests recent submissions from the SEC. This requires
an identifying `SEC_USER_AGENT` with your organization and contact email
before the request. Do not send a live request to reproduce a report.
