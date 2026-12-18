#!/usr/bin/env python3
"""Builds Slavic_Exam_Trainer.html (one self-contained file) from src/app.html + data/*.json + stills/.

Run:  python3 build.py

To add film stills: drop images into stills/<work id>/ (e.g. stills/october/horse.jpg) and re-run.
Work ids for films and music: october, marble, plastic, noman, debt, turbofolk, hiphop.
An optional text file with the same name (horse.txt) may hold up to three lines:
who appears / theme / how to recognise it.
"""
import base64, hashlib, json, mimetypes, pathlib

ROOT = pathlib.Path(__file__).resolve().parent
DATA = ROOT / "data"
MARK_A, MARK_B = "/*__DATA__*/", "/*__END__*/"


def cid(work, text):
    return work + "-" + hashlib.sha1(text.encode("utf-8")).hexdigest()[:8]


def main():
    cards = []
    for f in sorted(DATA.glob("cards_*.json")):
        for c in json.loads(f.read_text(encoding="utf-8")):
            text = c["text"].strip()
            cards.append({
                "id": cid(c["work"], text), "work": c["work"], "kind": c.get("kind", "passage"), "text": text,
                "speaker": c.get("speaker", ""), "characters": c.get("characters", ""),
                "themes": c.get("themes", ""), "tell": c.get("tell", ""),
            })
    essay_file = DATA / "essay.json"
    essay = json.loads(essay_file.read_text(encoding="utf-8")) if essay_file.exists() else {"works": {}, "themes": [], "prompts": [], "pairs": []}

    stills = ROOT / "stills"
    n_stills = 0
    if stills.exists():
        for img in sorted(stills.glob("*/*")):
            if img.suffix.lower() not in (".jpg", ".jpeg", ".png", ".webp", ".gif"):
                continue
            work = img.parent.name
            if work.startswith("_"):
                continue
            mime = mimetypes.guess_type(img.name)[0] or "image/jpeg"
            uri = "data:%s;base64,%s" % (mime, base64.b64encode(img.read_bytes()).decode())
            note = img.with_suffix(".txt")
            lines = [l.strip() for l in note.read_text(encoding="utf-8").splitlines() if l.strip()] if note.exists() else []
            lines += [""] * 3
            gist = essay.get("works", {}).get(work, {}).get("gist", "")
            cards.append({"id": cid(work, img.name), "work": work, "kind": "still", "text": "", "img": uri,
                          "speaker": "", "characters": lines[0], "themes": lines[1] or gist, "tell": lines[2]})
            n_stills += 1

    seen, uniq = set(), []
    for c in cards:
        if c["id"] not in seen:
            seen.add(c["id"])
            uniq.append(c)

    blob = json.dumps({"cards": uniq, "essay": essay}, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    src = (ROOT / "src" / "app.html").read_text(encoding="utf-8")
    a, b = src.index(MARK_A), src.index(MARK_B) + len(MARK_B)
    out = src[:a] + blob + src[b:]
    target = ROOT / "Slavic_Exam_Trainer.html"
    target.write_text(out, encoding="utf-8")
    per = {}
    for c in uniq:
        per[c["work"]] = per.get(c["work"], 0) + 1
    print("wrote %s (%d KB): %d cards (%d stills), %d themes, %d prompts, %d pairs" % (
        target.name, len(out) // 1024, len(uniq), n_stills, len(essay.get("themes", [])), len(essay.get("prompts", [])), len(essay.get("pairs", []))))
    print(", ".join("%s %d" % kv for kv in sorted(per.items())))


if __name__ == "__main__":
    main()
