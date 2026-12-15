#!/usr/bin/env python3
"""Compositor v2 — marketing-grade store screenshots in the reference style:
the screen inside a drawn device frame, a huge two-tone headline, layouts that
bleed off the canvas. Canvas 1320x2868. Copy comes from shots_copy.py.

Usage: compose2.py <lang> — reads build/screenshots/raw/<lang>/, writes
build/screenshots/final2/<lang>/01..05.png
"""
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1320, 2868
MEDEO = "Shared/Fonts/MedeoSans-Variable.ttf"
FDIR = os.path.join(os.path.dirname(__file__), "fonts")

# which font carries which language: Medeo is the house voice for every Latin
# and Cyrillic script; Noto steps in where Medeo has no glyphs.
NOTO = {
    "ja": "NotoSansJP.ttf", "ko": "NotoSansKR.ttf",
    "zh-Hans": "NotoSansSC.ttf", "zh-Hant": "NotoSansTC.ttf",
    "th": "NotoSansThai.ttf", "hi": "NotoSansDevanagari.ttf",
    "ar": "NotoSansArabic.ttf", "he": "NotoSansHebrew.ttf",
    "el": "NotoSans.ttf",
}
RTL = {"ar", "he"}
# languages with no upper/lower case distinction — skip the uppercasing
CASELESS = {"ar", "he", "hi", "ja", "ko", "th", "zh-Hans", "zh-Hant"}

_fontcache = {}
def font(lang, size, wght):
    key = (lang, size, wght)
    if key in _fontcache:
        return _fontcache[key]
    path = os.path.join(FDIR, NOTO[lang]) if lang in NOTO else MEDEO
    f = ImageFont.truetype(path, size)
    try:
        if lang in NOTO and lang != "el":
            f.set_variation_by_axes([wght])
        elif lang == "el":
            f.set_variation_by_axes([100, wght])
        else:
            f.set_variation_by_axes([wght])
    except Exception:
        pass
    _fontcache[key] = f
    return f

def up(lang, text):
    if lang in CASELESS:
        return text
    if lang == "tr":
        # Turkish keeps the dotted capital İ
        return "".join("İ" if c == "i" else "I" if c == "ı" else c.upper() for c in text)
    if lang == "el":
        # Greek drops the tonos in all-caps; Python's upper() keeps it, so strip
        # the combining acute after the case fold. The dialytika stays.
        import unicodedata
        return unicodedata.normalize("NFC", "".join(
            c for c in unicodedata.normalize("NFD", text.upper()) if c != "\u0301"))
    return text.upper()

# scripts whose words carry no spaces: a line may break between any two characters.
CHARBREAK = {"ja", "zh-Hans", "zh-Hant", "th"}

def wrap(draw, text, f, width, lang):
    # logical order everywhere — the rtl direction flag makes the bidi engine
    # order the glyphs; wrapping only decides where lines break.
    rtl = lang in RTL
    direction = "rtl" if rtl else "ltr"
    if lang in CHARBREAK:
        # Thai words are marked in the copy with zero-width spaces: break only
        # there or at a real space, never inside a word. CJK copy carries no
        # hints and may break between any two characters.
        if "\u200b" in text:
            tokens, cur, glue = [], "", ""
            for ch in text:
                if ch in (" ", "\u200b"):
                    if cur:
                        tokens.append((cur, glue))
                        cur = ""
                    glue = " " if ch == " " else ""
                else:
                    cur += ch
            if cur:
                tokens.append((cur, glue))
            lines, line = [], ""
            for w, g in tokens:
                cand = (line + g + w) if line else w
                if draw.textlength(cand.strip(), font=f, direction=direction) <= width:
                    line = cand
                else:
                    if line:
                        lines.append(line.strip())
                    line = w
            if line.strip():
                lines.append(line.strip())
            return lines
        # one line if it fits; otherwise split into two lines balanced by width,
        # so no orphan character ever stands alone.
        whole = text.strip()
        if draw.textlength(whole, font=f, direction=direction) <= width:
            return [whole]
        best, score = None, None
        # a line never opens with closing punctuation — the comma rides with
        # the phrase it ends, as Chinese and Japanese typesetting ask.
        nopunct = "，。、！？；：,.!?;:%）』」"
        for i in range(1, len(text)):
            a, b = text[:i].strip(), text[i:].strip()
            if not a or not b or b[0] in nopunct:
                continue
            wa = draw.textlength(a, font=f, direction=direction)
            wb = draw.textlength(b, font=f, direction=direction)
            if wa > width or wb > width:
                continue
            sc = abs(wa - wb)
            if score is None or sc < score:
                best, score = (a, b), sc
        if best:
            return list(best)
        # the text is long enough to need three lines: greedy fill.
        lines, line = [], ""
        for ch in text:
            t = line + ch
            if draw.textlength(t.strip(), font=f, direction=direction) <= width:
                line = t
            else:
                if line.strip():
                    lines.append(line.strip())
                line = "" if ch == " " else ch
        if line.strip():
            lines.append(line.strip())
        return lines
    lines, line = [], ""
    for w in text.split():
        t = (line + " " + w).strip()
        if draw.textlength(t, font=f, direction=direction) <= width:
            line = t
        else:
            if line:
                lines.append(line)
            line = w
    if line:
        lines.append(line)
    return lines

def widest(draw, lines, f, lang):
    direction = "rtl" if lang in RTL else "ltr"
    return max((draw.textlength(ln, font=f, direction=direction) for ln in lines), default=0)

# ---------- the device ----------

def device(screen, width):
    """Screen image (1320x2868 native) dressed as a phone of the given pixel width."""
    scale = width / screen.width
    sw, sh = width, int(screen.height * scale)
    bezel = max(14, int(30 * scale))
    scr = screen.resize((sw, sh), Image.LANCZOS).convert("RGBA")
    # rounded screen corners
    rad = int(150 * scale)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh], rad, fill=255)
    scr.putalpha(mask)
    dw, dh = sw + 2 * bezel, sh + 2 * bezel
    dev = Image.new("RGBA", (dw, dh), (0, 0, 0, 0))
    outer = rad + bezel
    ImageDraw.Draw(dev).rounded_rectangle([0, 0, dw - 1, dh - 1], outer, fill=(14, 14, 16, 255))
    dev.paste(scr, (bezel, bezel), scr)
    # the dynamic island — the pill the simulator never renders
    iw, ih = int(370 * scale), int(108 * scale)
    ix = bezel + (sw - iw) // 2
    iy = int(33 * scale)
    ImageDraw.Draw(dev).rounded_rectangle([ix, iy, ix + iw, iy + ih], ih // 2, fill=(0, 0, 0, 255))
    # a hair of glass edge light on the top-left rim
    rim = ImageDraw.Draw(dev)
    rim.rounded_rectangle([1, 1, dw - 2, dh - 2], outer - 1, outline=(70, 70, 74, 160), width=2)
    return dev

def shadowed(dev_img, blur=44, dy=34, opacity=110):
    sil = Image.new("RGBA", dev_img.size, (0, 0, 0, 0))
    alpha = dev_img.split()[3].point(lambda a: min(a, opacity))
    black = Image.new("RGBA", dev_img.size, (0, 0, 0, 255))
    sil.paste(black, (0, 0), alpha)
    return sil.filter(ImageFilter.GaussianBlur(blur)), dy

def rotated(img, angle):
    return img.rotate(angle, expand=True, resample=Image.BICUBIC)

# ---------- the layout ----------

def compose_shot(raw_path, headline, subline, out_path, lang="en",
                 canvas="black", layout="hero", tilt=-6, zoom=1.0):
    raw = Image.open(raw_path).convert("RGB")
    # cut the system chrome: status bar top, home strip bottom
    raw = raw.crop((0, 0, raw.width, raw.height - 24))
    bg = (10, 10, 12) if canvas == "black" else (250, 250, 248)
    ink = (255, 255, 255) if canvas == "black" else (0, 0, 0)
    grey = (150, 150, 150)
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    margin = 96

    # headline — huge, tight, two lines max
    hf_size = 150
    hf = font(lang, hf_size, 800)
    hl = up(lang, headline)
    rtl = lang in RTL
    lines = wrap(d, hl, hf, W - 2 * margin, lang)
    while (len(lines) > 2 or widest(d, lines, hf, lang) > W - 2 * margin) and hf_size > 64:
        hf_size -= 6
        hf = font(lang, hf_size, 800)
        lines = wrap(d, hl, hf, W - 2 * margin, lang)
    y = 150
    lh = int(hf_size * 1.04)
    direction = "rtl" if rtl else "ltr"
    anchor = "ra" if rtl else "la"
    for ln in lines:
        if rtl:
            d.text((W - margin, y), ln, font=hf, fill=ink, direction="rtl", anchor="ra")
        else:
            d.text((margin, y), ln, font=hf, fill=ink)
        # Arabic/Thai/Devanagari reach far past the Latin line box — advance by
        # real ink height when it exceeds the tight Latin leading.
        bb = d.textbbox(((W - margin) if rtl else margin, y), ln, font=hf,
                        direction=direction, anchor=anchor)
        ink_bottom = bb[3] - y
        y += max(lh, ink_bottom + int(hf_size * 0.22))
    y += 34
    # subline — grey, smaller, lighter
    sf = font(lang, 54, 450)
    for ln in wrap(d, up(lang, subline), sf, W - 2 * margin - 120, lang)[:3]:
        if rtl:
            d.text((W - margin, y), ln, font=sf, fill=grey, direction="rtl", anchor="ra")
        else:
            d.text((margin, y), ln, font=sf, fill=grey)
        bb = d.textbbox(((W - margin) if rtl else margin, y), ln, font=sf,
                        direction=direction, anchor=anchor)
        ink_bottom = bb[3] - y
        y += max(64, ink_bottom + 14)

    # the phone
    pw = int(1140 * zoom)
    dev = device(raw, pw)
    if layout == "tilt":
        dev = rotated(dev, tilt)
    devshadow, sdy = shadowed(dev)
    if layout == "hero":
        x = (W - dev.width) // 2
        yy = int(H * 0.31)
    elif layout == "tilt":
        x = int(W * 0.5 - dev.width * 0.5 + W * 0.08)
        yy = int(H * 0.30)
    elif layout == "zoom":
        x = int((W - dev.width) * 0.62)
        yy = int(H * 0.34)
    else:
        x, yy = (W - dev.width) // 2, int(H * 0.32)
    # tall scripts push the copy block lower — the phone yields rather than overlaps
    yy = max(yy, y + 30)
    # shadow then device
    img.paste(devshadow.convert("RGB"), (x, yy + sdy), devshadow)
    img.paste(dev.convert("RGB"), (x, yy), dev)
    img.save(out_path)
    print(out_path)

if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(__file__))
    from shots_copy import SHOTS, LANGS
    lang = sys.argv[1] if len(sys.argv) > 1 else "en"
    rawdir = f"build/screenshots/raw/{lang}"
    outdir = f"build/screenshots/final/{lang}"
    os.makedirs(outdir, exist_ok=True)
    copy = SHOTS[lang if lang in SHOTS else "en"]
    for i, key in enumerate(["day", "lab", "whales", "urge", "lock"], 1):
        c = copy[key]
        compose_shot(f"{rawdir}/{key}.png", c["h"], c["p"],
                     f"{outdir}/{i:02d}-{key}.png", lang,
                     c.get("canvas", "black"), c.get("layout", "hero"),
                     c.get("tilt", -6), c.get("zoom", 1.0))
