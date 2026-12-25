"""Check the staged bilingual documentation and portal destinations."""
import posixpath
import re
import subprocess
import sys
from html.parser import HTMLParser

QILIN = "0UsefulExamples/ex_qilin_remastered_/README.md"
PORTAL = {QILIN, "ports/tic80/farmer/README.md", "0UsefulExamples/ex_quantum_miner_/README.md",
          "docs/GETTING_STARTED.md", "docs/CREATE_YOUR_FIRST_GAME.md"}
DOCUMENTS = PORTAL | {
    "README.md", "docs/AI_COLLABORATION_GUIDE.md",
    "docs/GAME_CONTRIBUTION_GUIDE.md", "docs/GAME_LICENSE_GUIDE.md",
    "templates/game/README.md", "templates/game/LICENSE_SCOPE.md",
    "templates/game/GAME_DESIGN_BRIEF.md",
}
EN = '<a name="english"></a>'
TW = '<a name="zh-tw"></a>'
NAV = "[English](#english) · [台灣正體中文](#zh-tw)"
FENCE = re.compile(r"^```[^\n]*\n.*?^```$", re.M | re.S)


def check_document(path, text, paths):
    if text.count(EN) != 1 or text.count(TW) != 1 or not text.startswith(EN):
        yield "expected unique English then zh-tw anchors"
        return
    en, tw = text.split(TW)
    if "<details" in text or not re.search(r"[一-龥]", tw.replace(NAV, "")):
        yield "expected continuous translations"
    if FENCE.findall(en) != FENCE.findall(tw):
        yield "code blocks differ"
    if path != "README.md" and en.count("\n## ") != tw.count("\n## "):
        yield "section counts differ"
    for lang, part in (("english", en), ("zh-tw", tw)):
        if NAV not in part.splitlines()[:8] or not re.search(r"^# .+", part, re.M):
            yield f"{lang} needs a title and language links"
        prose = FENCE.sub("", part)
        if "```" in prose:
            yield f"{lang} has an unmatched code fence"
        for link in re.findall(r"\]\(([^)]+)\)", prose):
            if "://" in link:
                continue
            file, _, anchor = link.partition("#")
            target = posixpath.normpath(posixpath.join(posixpath.dirname(path), file)) if file else path
            if target not in paths and not any(p.startswith(target + "/") for p in paths):
                yield f"missing {link}"
            if target in DOCUMENTS:
                valid = {"english", "zh-tw"} if not file else {lang}
                if not anchor and lang == "english" and file:
                    continue
                if anchor not in valid:
                    yield f"wrong language destination {link}"


class Portal(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = set()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "a" and "data-doc" in attrs:
            self.links.add(attrs.get("href"))


def main():
    def git(*args):
        return subprocess.check_output(["git", *args]).decode("utf-8")

    paths = set(git("ls-files", "-z").split("\0"))
    errors = []
    for path in sorted(DOCUMENTS):
        if path not in paths:
            errors.append(f"missing {path}")
            continue
        errors.extend(f"{path}: {msg}" for msg in check_document(path, git("show", ":" + path), paths))
    parser = Portal()
    parser.feed(git("show", ":index.html"))
    base = "https://github.com/wslu42/QArcade/blob/main/"
    if parser.links != {base + path + "#english" for path in PORTAL}:
        errors.append("check data-doc links in index.html")
    print(*errors, sep="\n")
    print(f"Checked {len(DOCUMENTS)} documents and {len(parser.links)} portal links")
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
