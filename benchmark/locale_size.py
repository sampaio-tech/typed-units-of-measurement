import argparse
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "package:typed_units_of_measurement"


def measure(dart, directory, languages):
    path = directory / "main.dart"
    output = directory / "main.dill"
    imports = [f"import '{PACKAGE}/l10n/{key}.dart' as lang{number};"
               for number, key in enumerate(languages)]
    library = "localization" if languages else "typed_units_of_measurement"
    imports.append(f"import '{PACKAGE}/{library}.dart';")
    if languages:
        names = ",".join(f"lang{i}.catalog" for i in range(len(languages)))
        formatter = f"MeasurementFormatter.localized(UnitLocalizations([{names}]).lookup(args.first))"
    else:
        formatter = "MeasurementFormatter(locale:args.first, display:UnitDisplay.name)"
    path.write_text("\n".join(imports) +
                    f"\nvoid main(List<String> args) {{print({formatter}.format(Units.meter(2)));}}\n",
                    encoding="utf-8")
    subprocess.run([dart, "compile", "kernel", "--no-link-platform", "--no-embed-sources",
                    "-o", str(output), str(path)], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    return output.stat().st_size


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dart", default="dart")
    args = parser.parse_args()
    all_languages = sorted(p.stem for p in (ROOT / "lib/l10n").glob("*.dart"))
    with tempfile.TemporaryDirectory(dir=ROOT / ".dart_tool") as folder:
        directory = Path(folder)
        baseline = measure(args.dart, directory, [])
        print("base", baseline)
        for languages in [["pt"], ["ar"], ["pt", "ar", "en", "he"], all_languages]:
            size = measure(args.dart, directory, languages)
            label = ",".join(languages) if len(languages) < 10 else "all"
            print(label, size, f"(+{size - baseline})")


if __name__ == "__main__":
    main()
