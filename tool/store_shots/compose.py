#!/usr/bin/env python3
"""Compose App Store screenshots (1242x2688) from raw simulator captures.

Raw captures: <raw>/<locale>/<name>.png (see capture.sh). Copy:
docs/store/copy_1.2.8.json. Output: <out>/<locale>/NN_<slide>.png.

Usage: compose.py RAW OUT [locale ...]
Renders each slide as HTML with headless Chrome.
"""
import html
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
COPY = json.loads((ROOT / "docs/store/copy_1.2.8.json").read_text())
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1242, 2688
RTL = {"ar", "ur", "fa"}

FONTS = (
    "https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700"
    "&family=Manrope:wght@500;600;700&family=Amiri:wght@700"
    "&family=Noto+Naskh+Arabic:wght@500;600"
    "&family=Noto+Nastaliq+Urdu:wght@600"
    "&family=Noto+Serif+JP:wght@700&family=Noto+Sans+JP:wght@500"
    "&display=block"
)


def fonts(loc):
    if loc == "ur":
        return "'Noto Nastaliq Urdu', serif", "'Noto Naskh Arabic', sans-serif"
    if loc in RTL:
        return "'Amiri', serif", "'Noto Naskh Arabic', sans-serif"
    if loc == "ja":
        return "'Noto Serif JP', serif", "'Noto Sans JP', sans-serif"
    return "'Cinzel', serif", "'Manrope', sans-serif"


def esc(t):
    return html.escape(t).replace("\n", "<br>")


def phone(src, w, extra=""):
    return (
        f'<div class="phone" style="width:{w}px;{extra}">'
        f'<img src="{src}"></div>'
    )


def page(loc, slide, raw):
    head_font, body_font = fonts(loc)
    latin = loc not in RTL and loc != "ja"
    r = lambda n: (raw / loc / f"{n}.png").as_uri()  # noqa: E731
    title, sub = COPY[slide][loc] if slide in COPY else ("", "")
    body = ""
    badge = ""
    # Nastaliq stacks tall: smaller type with a looser line keeps two lines apart.
    title_size = 92 if latin else (78 if loc == "ur" else 104 if loc in RTL else 84)
    if slide in ("alarm", "missions", "ramadan", "holy"):
        badge = f'<div class="badge">{esc(COPY["new"][loc])}</div>'

    if slide == "alarm":
        body = phone(r("ring_walk"), 860, "top:760px;left:191px")
    elif slide == "missions":
        labels = COPY["mission_labels"][loc]
        names = ["ring_walk", "ring_dhikr", "ring_sink"]
        pos = [(40, 860, -5), (361, 800, 0), (682, 860, 5)]
        for (x, y, rot), n, lab in zip(pos, names, labels):
            body += phone(
                r(n), 520,
                f"top:{y}px;left:{x}px;transform:rotate({rot}deg);"
                + ("z-index:2;" if rot == 0 else ""),
            )
            body += (
                f'<div class="chip" style="top:{y - 92}px;left:{x}px;'
                f'width:520px">{esc(lab)}</div>'
            )
    elif slide == "ramadan":
        body = phone(r("imsakiye"), 860, "top:760px;left:191px")
        body += '<div class="crescent">☾</div>'
    elif slide == "holy":
        body = phone(r("kadir"), 820, "top:900px;left:211px")
        notes = COPY["holy_notif"][loc]
        for i, t in enumerate(notes):
            body += (
                f'<div class="notif" style="top:{780 + i * 150}px;'
                f'left:{70 + i * 28}px;opacity:{0.78 + i * 0.11}">'
                f'<div class="nicon">✦</div><div class="ntext">'
                f'<b>Digital Minaret</b><span>✨ {esc(t)}</span></div></div>'
            )
    elif slide == "daynight":
        n, d = COPY["daynight_labels"][loc]
        body = phone(r("home_night"), 600,
                     "top:860px;left:40px;transform:rotate(-4deg)")
        body += phone(r("home_day"), 600,
                      "top:960px;left:602px;transform:rotate(4deg)")
        body += f'<div class="lab" style="top:2290px;left:40px">{esc(n)}</div>'
        body += f'<div class="lab" style="top:2390px;left:602px">{esc(d)}</div>'
    elif slide == "free":
        body = phone(r("home_ramadan"), 700, "top:1080px;left:271px")
        body += '<div class="noads">' + "".join(
            f'<span>{esc(x)}</span>' for x in ["✕ AD", "✕ $", "✕ ⌖"]
        ) + "</div>"
    elif slide == "qibla":
        body = phone(r("qibla"), 860, "top:760px;left:191px")
    elif slide == "adhan":
        body = phone(r("adhan"), 600,
                     "top:840px;left:40px;transform:rotate(-3deg)")
        body += phone(r("calculation"), 600,
                      "top:940px;left:602px;transform:rotate(3deg)")
    elif slide == "languages":
        body = phone(r("language"), 760, "top:900px;left:241px")
        chips = ["English", "Türkçe", "العربية", "Français",
                 "Indonesia", "اردو", "فارسی", "日本語"]
        spots = [(60, 1000), (930, 1080), (40, 1400), (900, 1480),
                 (60, 1800), (960, 1880), (70, 2200), (930, 2260)]
        for c, (x, y) in zip(chips, spots):
            body += f'<div class="lang" style="left:{x}px;top:{y}px">{c}</div>'

    pill = esc(COPY["pill"][loc])
    direction = "rtl" if loc in RTL else "ltr"
    upper = "uppercase" if latin else "none"
    return f"""<!DOCTYPE html><html lang="{loc}" dir="{direction}"><head><meta charset="utf-8">
<link rel="stylesheet" href="{FONTS}">
<style>
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;background:
 radial-gradient(ellipse 60% 38% at 50% 0%,rgba(255,217,143,.30),transparent 70%),
 linear-gradient(180deg,#0d1a33 0%,#081226 45%,#050b18 100%);
 color:#fff;font-family:{body_font}}}
.beam{{position:absolute;left:50%;top:0;width:420px;height:{H}px;
 transform:translateX(-50%);background:linear-gradient(180deg,
 rgba(255,231,180,.16),rgba(255,231,180,.04) 55%,transparent 80%);
 filter:blur(30px)}}
.stars{{position:absolute;inset:0;background-image:
 radial-gradient(1.6px 1.6px at 12% 18%,#fff8,transparent),
 radial-gradient(1.2px 1.2px at 82% 12%,#fff7,transparent),
 radial-gradient(1.4px 1.4px at 68% 34%,#fff6,transparent),
 radial-gradient(1.1px 1.1px at 24% 46%,#fff5,transparent),
 radial-gradient(1.5px 1.5px at 90% 58%,#fff6,transparent),
 radial-gradient(1.2px 1.2px at 8% 72%,#fff5,transparent),
 radial-gradient(1.3px 1.3px at 40% 8%,#fff7,transparent),
 radial-gradient(1.1px 1.1px at 56% 64%,#fff4,transparent)}}
.head{{position:absolute;top:150px;left:70px;right:70px;text-align:center;z-index:5}}
h1{{font-family:{head_font};font-weight:700;font-size:{title_size}px;
 line-height:{'1.6' if loc == 'ur' else '1.18'};letter-spacing:{'3px' if latin else '0'};text-transform:{upper};
 background:linear-gradient(180deg,#fff3d6,#ffd98f 55%,#d9a54a);
 -webkit-background-clip:text;color:transparent;
 filter:drop-shadow(0 4px 18px rgba(255,200,110,.25))}}
.rule{{width:120px;height:2px;margin:34px auto 30px;
 background:linear-gradient(90deg,transparent,#ffd98f,transparent)}}
p.sub{{font-size:{44 if loc != 'ja' else 40}px;line-height:1.45;color:#d9e1f2;
 opacity:.92;font-weight:500}}
.badge{{display:inline-block;margin-bottom:34px;padding:12px 30px;
 border-radius:40px;border:2px solid #ffd98f;color:#ffd98f;font-weight:700;
 font-size:34px;letter-spacing:{'6px' if latin else '0'};
 background:rgba(255,217,143,.08)}}
.phone{{position:absolute;border-radius:{"86px"};padding:16px;
 background:linear-gradient(145deg,#2a3242,#0b0f18 40%,#1c2230);
 box-shadow:0 0 0 2px rgba(255,217,143,.35),0 50px 120px rgba(0,0,0,.65),
 0 0 90px rgba(255,200,110,.12)}}
.phone img{{display:block;width:100%;border-radius:72px}}
.chip,.lab{{position:absolute;text-align:center;color:#ffd98f;font-weight:700;
 font-size:44px;letter-spacing:{'4px' if latin else '0'};z-index:3}}
.lab{{width:600px}}
.notif{{position:absolute;z-index:6;width:900px;display:flex;gap:26px;
 align-items:center;padding:30px 34px;border-radius:44px;
 background:rgba(245,240,230,.93);color:#111;
 box-shadow:0 24px 60px rgba(0,0,0,.45)}}
.nicon{{width:84px;height:84px;border-radius:20px;flex:none;
 background:linear-gradient(145deg,#13213d,#0a1428);color:#ffd98f;
 font-size:46px;display:flex;align-items:center;justify-content:center}}
.ntext b{{display:block;font-size:30px;color:#555;font-weight:600}}
.ntext span{{display:block;font-size:40px;font-weight:700;margin-top:4px}}
.crescent{{position:absolute;top:640px;right:120px;font-size:150px;
 color:#ffd98f;opacity:.0}}
.lang{{position:absolute;z-index:4;padding:16px 34px;border-radius:50px;
 border:2px solid rgba(255,217,143,.6);background:rgba(10,20,40,.85);
 color:#fff3d6;font-size:40px;font-weight:600}}
.noads{{display:none}}
.pill{{position:absolute;bottom:90px;left:50%;transform:translateX(-50%);
 white-space:nowrap;padding:22px 46px;border-radius:60px;z-index:9;
 border:2px solid rgba(255,217,143,.55);background:rgba(5,11,24,.92);
 color:#fff3d6;font-size:{30 if latin else 34}px;font-weight:700;
 letter-spacing:{'3px' if latin else '0'}}}
.fade{{position:absolute;left:0;right:0;bottom:0;height:520px;z-index:7;
 background:linear-gradient(180deg,transparent,#050b18 78%)}}
</style></head><body>
<div class="beam"></div><div class="stars"></div>
<div class="head">{badge}<h1>{esc(title)}</h1><div class="rule"></div>
<p class="sub">{esc(sub)}</p></div>
{body}
<div class="fade"></div>
<div class="pill">{pill}</div>
</body></html>"""


def render(loc, slide, idx, raw, out):
    d = out / loc
    d.mkdir(parents=True, exist_ok=True)
    src = d / f"_{slide}.html"
    src.write_text(page(loc, slide, raw), encoding="utf-8")
    png = d / f"{idx:02d}_{slide}.png"
    subprocess.run(
        [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
         "--allow-file-access-from-files", f"--window-size={W},{H}",
         "--force-device-scale-factor=1",
         f"--user-data-dir={out / '.chrome'}", "--virtual-time-budget=8000",
         f"--screenshot={png}", src.as_uri()],
        capture_output=True,
    )
    # Chrome may exit non-zero after writing the file; the file is the check.
    if not png.exists() or png.stat().st_mtime < src.stat().st_mtime:
        raise SystemExit(f"Chrome failed on {src}")
    src.unlink()
    return png


def main():
    raw, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    locs = sys.argv[3:] or list(COPY["pill"].keys())
    only = None
    if locs and locs[0].startswith("slide="):
        only = locs.pop(0)[6:].split(",")
        locs = locs or list(COPY["pill"].keys())
    for loc in locs:
        for i, slide in enumerate(COPY["slides"], 1):
            if only and slide not in only:
                continue
            print(render(loc, slide, i, raw, out))


if __name__ == "__main__":
    main()
