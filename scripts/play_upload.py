#!/usr/bin/env python3
"""Upload a built AAB to Google Play through the Play Developer API.

The browser can't carry a 78 MB bundle (the Chrome tool stops at 10 MB),
so this talks to the API directly, like `altool` does for iOS.

Key: ~/.play/digital-minaret-service-account.json (outside the repo; the
same service account Qurb uses, qurb-play-release@digital-minaret...).
Override with PLAY_SERVICE_ACCOUNT.

  # Can the key see the app? Lists the tracks, changes nothing.
  python3 scripts/play_upload.py --check

  # Upload and leave a draft release on the track (default: production).
  python3 scripts/play_upload.py --notes notes.txt

  # Same, but roll it out (on production this sends it for review).
  python3 scripts/play_upload.py --notes notes.txt --status completed

  # Promote a bundle Play already has (e.g. from internal) to production.
  python3 scripts/play_upload.py --version-code 37 --notes notes.txt \
      --status completed

Needs PyJWT with cryptography (already used by the ASC scripts).
"""

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

import jwt

PACKAGE = "com.osmyildiz.digitalminaret"
API = "https://androidpublisher.googleapis.com/androidpublisher/v3"
UPLOAD = "https://androidpublisher.googleapis.com/upload/androidpublisher/v3"
DEFAULT_KEY = "~/.play/digital-minaret-service-account.json"
DEFAULT_AAB = "build/app/outputs/bundle/release/app-release.aab"


def token(key_path):
    sa = json.load(open(os.path.expanduser(key_path)))
    now = int(time.time())
    assertion = jwt.encode(
        {
            "iss": sa["client_email"],
            "scope": "https://www.googleapis.com/auth/androidpublisher",
            "aud": sa["token_uri"],
            "iat": now,
            "exp": now + 3000,
        },
        sa["private_key"],
        algorithm="RS256",
    )
    body = urllib.parse.urlencode({
        "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
        "assertion": assertion,
    }).encode()
    resp = urllib.request.urlopen(sa["token_uri"], data=body)
    return json.load(resp)["access_token"], sa["client_email"]


class Play:
    def __init__(self, tok):
        self.tok = tok

    def call(self, method, path, body=None, base=API, raw=None,
             ctype="application/json"):
        data = raw if raw is not None else (
            json.dumps(body).encode() if body is not None else None)
        req = urllib.request.Request(
            f"{base}/applications/{PACKAGE}{path}",
            data=data,
            method=method,
            headers={"Authorization": "Bearer " + self.tok,
                     "Content-Type": ctype},
        )
        try:
            text = urllib.request.urlopen(req, timeout=900).read()
        except urllib.error.HTTPError as e:
            sys.exit(f"{method} {path} -> {e.code}\n{e.read().decode()}")
        return json.loads(text) if text else {}


def print_tracks(play, edit):
    for t in play.call("GET", f"/edits/{edit}/tracks").get("tracks", []):
        rel = [(r.get("name"), r.get("status"), r.get("versionCodes"))
               for r in t.get("releases", [])]
        print(f"  {t['track']}: {rel}")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--check", action="store_true")
    p.add_argument("--aab", default=DEFAULT_AAB)
    p.add_argument("--track", default="production")
    p.add_argument("--status", default="draft",
                   choices=["draft", "completed"])
    p.add_argument("--notes", help="en-US release notes file, or a .json "
                   "object of {play language code: text}")
    p.add_argument("--name", help="release name (default: from the AAB)")
    p.add_argument("--version-code", type=int,
                   help="release a bundle Play already has (e.g. one on "
                        "internal) instead of uploading --aab")
    a = p.parse_args()

    tok, who = token(os.environ.get("PLAY_SERVICE_ACCOUNT", DEFAULT_KEY))
    print("service account:", who)
    play = Play(tok)
    edit = play.call("POST", "/edits", {})["id"]

    if a.check:
        print_tracks(play, edit)
        play.call("DELETE", f"/edits/{edit}")
        print("ok: the key can read this app (nothing changed)")
        return

    if a.version_code:
        code = a.version_code
        print("using versionCode", code, "already on Play (no upload)")
    else:
        with open(a.aab, "rb") as f:
            blob = f.read()
        print(f"uploading {a.aab} ({len(blob) / 1e6:.1f} MB)...")
        bundle = play.call("POST",
                           f"/edits/{edit}/bundles?uploadType=media",
                           base=UPLOAD, raw=blob,
                           ctype="application/octet-stream")
        code = bundle["versionCode"]
        print("uploaded versionCode", code)

    release = {"versionCodes": [str(code)], "status": a.status}
    if a.name:
        release["name"] = a.name
    if a.notes:
        if a.notes.endswith(".json"):
            notes = json.load(open(a.notes))
            # docs/store/play_*.json keeps the notes under "notes", next
            # to the listings; a bare {lang: text} file works too.
            notes = notes.get("notes", notes)
        else:
            notes = {"en-US": open(a.notes).read()}
        release["releaseNotes"] = []
        for lang, text in notes.items():
            text = text.strip()
            if len(text) > 500:
                sys.exit(f"{lang} release notes are {len(text)} chars; "
                         "Play allows 500")
            release["releaseNotes"].append({"language": lang, "text": text})
    # Keep the live releases on the track (a draft must not push out what
    # users have now); only older drafts are replaced.
    current = play.call("GET", f"/edits/{edit}/tracks/{a.track}")
    kept = [r for r in current.get("releases", [])
            if r.get("status") != "draft"]
    if a.status == "completed":
        kept = []  # a completed release supersedes the old one
    play.call("PUT", f"/edits/{edit}/tracks/{a.track}",
              {"track": a.track, "releases": kept + [release]})
    play.call("POST", f"/edits/{edit}:commit")
    print(f"committed: {a.track} {a.status} versionCode {code}")


if __name__ == "__main__":
    main()
