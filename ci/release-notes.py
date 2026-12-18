"""Generate GitHub and PECL release notes from the same commit range."""

from datetime import datetime, timezone
from html import escape
from pathlib import Path
import subprocess
import sys
from xml.dom import minidom


def git(*args):
    return subprocess.check_output(["git", *args]).decode("utf-8")


revision, version, output = sys.argv[1:]
work = Path(output)
# Start at the parent so tagging HEAD does not empty the release notes.
previous = git("describe", "--tags", "--abbrev=0", "--match", "v[0-9]*",
               revision + "^").strip()
history = git("log", "--reverse", "--no-merges", "--no-color", "--no-notes",
              "--no-show-signature", "--no-patch", "--encoding=UTF-8",
              "--format=%H %s", f"refs/tags/{previous}..{revision}")
repo = "https://github.com/Whissi/realpath_turbo"
markdown = [f"## Changes since {previous}", ""]
notes = []
for line in history.split("\n"):
    if not line:
        continue
    sha, subject = line.split(" ", 1)
    notes.append(f"- {subject} ({sha[:10]})")
    markdown.append(f"- {escape(subject, quote=False)} ([{sha[:10]}]({repo}/commit/{sha}))")

if not notes:
    sys.exit(f"No commits since {previous}")
markdown.extend(["", f"[Full diff]({repo}/compare/{previous}...{revision})", ""])
(work / "notes.md").write_text("\n".join(markdown), encoding="utf-8")

# Only update the archived manifest. The API version is independent.
package = minidom.parseString(git("show", revision + ":package.xml"))
timestamp = int(git("show", "-s", "--no-show-signature", "--format=%ct", revision))
package.getElementsByTagName("date")[0].firstChild.data = datetime.fromtimestamp(
    timestamp, timezone.utc).date().isoformat()
release = package.getElementsByTagName("version")[0].getElementsByTagName("release")[0]
release.firstChild.data = version
package.getElementsByTagName("notes")[0].firstChild.data = (
    "\n\t\t" + "\n\t\t".join(notes) + "\n\t"
)
(work / "package.xml").write_bytes(package.toxml(encoding="UTF-8") + b"\n")
