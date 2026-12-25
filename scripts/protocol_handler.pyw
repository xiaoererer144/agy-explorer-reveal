"""Native Windows URL protocol handler for agyreveal:// (zero browser tab!)."""
import hmac
import os
import subprocess
import sys
import urllib.parse

import explorer_ctl

TOKEN = explorer_ctl.load_or_create_token()


def main():
    if len(sys.argv) < 2:
        return
    raw_url = sys.argv[1].strip()
    parsed = urllib.parse.urlparse(raw_url)
    if parsed.scheme.lower() != "agyreveal":
        return

    action = (parsed.netloc or parsed.path.lstrip("/")).lower()
    qs = urllib.parse.parse_qs(parsed.query)
    req_token = (qs.get("token") or [""])[0]

    if not req_token or not hmac.compare_digest(req_token, TOKEN):
        return

    if action == "settings":
        settings_py = os.path.join(explorer_ctl.BASE_DIR, "settings_ui.pyw")
        pyw = sys.executable
        subprocess.Popen([pyw, settings_py], shell=False)
        return

    if action in ("reveal", "open", ""):
        raw_path = (qs.get("path") or [""])[0]
        mode_override = (qs.get("mode") or [None])[0]
        explorer_ctl.reveal_in_explorer(raw_path, mode_override=mode_override)


if __name__ == "__main__":
    main()
