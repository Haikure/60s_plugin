"""Package the QML plugin in the single-directory PenMods ZIP format."""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
meta = json.loads((root / "metadata.json").read_text())
files = [root / "metadata.json", root / meta["icon"], root / "LICENSE"]
files.extend(sorted((root / "licenses").glob("*.txt")))
files.extend(sorted(p for p in (root / "qml").iterdir() if p.suffix in {".qml", ".js"}))
if root / meta["main_qml"] not in files:
    raise ValueError("插件入口缺失 " + meta["main_qml"])
out = root / "dist" / f'{meta["id"]}-{meta["version"]}.zip'
out.parent.mkdir(exist_ok=True)
with TemporaryDirectory(dir=out.parent) as staging:
    temp = Path(staging) / out.name
    with ZipFile(temp, "w", ZIP_DEFLATED) as archive:
        for path in files:
            archive.write(path, (Path(meta["id"]) / path.relative_to(root)).as_posix())
    temp.replace(out)
print(out)
