import argparse
import base64
import hashlib
import json
import re
import subprocess
import tarfile
import tempfile
from collections import defaultdict
from pathlib import Path

VERSION = "48.0.0"
INTEGRITY = {
    "cldr-core": "iQnK68eOjEsHEOwCvi2CI7xbjcVlCdaSNTQrkwCgEMnyZUbHCgF0GPw2CXi0D2IGz+9Pj80cmcWzRFcF6zdrYQ==",
    "cldr-units-full": "EVHnOIXcn4BAM4HQdMlaNzP/mxjNSg/j83EVkiQEdXhtjaCZQDwP32E4DEVABpIYZPBu9pzg1WzlUBVgt+VvNg==",
    "cldr-numbers-full": "bPTCfVDc0KRdRCRES155EZX1U0ZjUnc9AgiyKPH7K+mXWgCPLx7CzxvYY0IXGTF8W6ig+2hbG5V7oHMenA8iGQ=="
}
ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / ".dart_tool" / "cldr" / VERSION
BIDI = re.compile("[\u061c\u200e\u200f\u202a-\u202e\u2066-\u2069\u2028\u2029]")
WIDTHS = ("long", "short", "narrow")


def archive(name, offline):
    path = CACHE / (name + ".tgz")
    if not path.exists():
        if offline:
            raise FileNotFoundError(path)
        url = f"https://registry.npmjs.org/{name}/-/{name}-{VERSION}.tgz"
        content = subprocess.check_output(["curl", "-fsSL", "--retry", "2", url])
    else:
        content = path.read_bytes()
    if base64.b64encode(hashlib.sha512(content).digest()).decode() != INTEGRITY[name]:
        raise ValueError(f"Invalid SHA-512 for {name}")
    if not path.exists():
        path.write_bytes(content)
    return tarfile.open(path, "r:gz")


def verify_license(archive, license_text):
    if archive.extractfile("package/LICENSE").read().decode() != license_text:
        raise ValueError("CLDR archive licenses differ")


def locales(archive, key):
    for member in archive:
        if member.name.endswith("/" + key + ".json"):
            tag = member.name.split("/")[2]
            yield tag, json.load(archive.extractfile(member))["main"][tag][key]


def compact(data):
    text = json.dumps(data, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    if "'''" in text:
        raise ValueError("Raw string delimiter in data")
    return BIDI.sub(lambda match: json.dumps(match[0])[1:-1], text)


def literal(text):
    return compact(text).replace("$", r"\$")


def number_format(data, systems):
    system = data["defaultNumberingSystem"]
    digits = systems[system]["_digits"]
    zero = ord(digits[0])
    if [ord(digit) for digit in digits] != list(range(zero, zero + 10)):
        raise ValueError(system)
    symbols = data["symbols-numberSystem-" + system]
    decimal, group, minus = (literal(symbols[k]) for k in ("decimal", "group", "minusSign"))
    pattern = data["decimalFormats-numberSystem-" + system]["standard"]
    if not re.fullmatch(r"(?:#+,)+#*0\.###", pattern):
        raise ValueError(pattern)
    groups = pattern.split(".")[0].split(",")
    first = len(groups[-1])
    second = first if len(groups) == 2 else len(groups[-2])
    minimum = int(data["minimumGroupingDigits"])
    return f"const LocaleDigits({zero},{decimal},{group},{minus},{first},{second},{minimum})"


def patterns(units, mapping):
    result = {}
    for identifier, key in mapping.items():
        widths = []
        for width in WIDTHS:
            forms = {name.removeprefix("unitPattern-count-"): value
                     for name, value in units[width][key].items()
                     if name.startswith("unitPattern-count-")}
            other = forms["other"]
            if not set(forms) <= {"zero", "one", "two", "few", "many", "other"}:
                raise ValueError(forms)
            if not all(forms.values()) or any("↑↑↑" in v or "∅∅∅" in v for v in forms.values()):
                raise ValueError(forms)
            distinct = {k: v for k, v in forms.items() if v != other}
            widths.append(dict(other=other, **distinct) if distinct else other)
        result[identifier] = widths
    return compact(result)


def relation(text):
    match = re.fullmatch(r"([nivfte])(?: % ([0-9]+))? (!?=) ([0-9.,]+)", text)
    if not match:
        raise ValueError(text)
    operand, modulus, operator, ranges = match.groups()
    bounds = []
    for term in ranges.split(","):
        values = term.split("..")
        bounds.extend([int(values[0]), int(values[-1])])
    negate = "!" if operator == "!=" else ""
    return f"{negate}digits.matches(Operand.{operand},{modulus or 0},const {bounds})"


def cardinal_source(name, rules):
    lines = [f"Cardinal {name}(PluralDigits digits) {{"]
    for category, rule in rules:
        if category == "other":
            continue
        condition = " || ".join(" && ".join(map(relation, clause.split(" and ")))
                               for clause in rule.split(" or "))
        lines.append(f"if ({condition}) {{return Cardinal.{category};}}")
    return "\n".join(lines + ["return Cardinal.other;", "}"])


def plural_locale(tag, parents, plurals):
    while tag not in plurals:
        if tag in parents and parents[tag] != "und":
            tag = parents[tag]
        elif "-" in tag:
            tag = tag.rsplit("-", 1)[0]
        else:
            return "und"
    return tag


def routing(available, parents, likely, aliases):
    languages = {tag.split("-")[0] for tag in available}
    language = {k.lower(): v["_replacement"].lower()
                for k, v in aliases["languageAlias"].items()
                if v["_replacement"].split("-")[0] in languages}
    script = {k.lower(): v["_replacement"].lower()
              for k, v in aliases["scriptAlias"].items()}
    territory = {k.lower(): v["_replacement"].lower()
                 for k, v in aliases["territoryAlias"].items()
                 if " " not in v["_replacement"]}
    scripts = {k.lower(): v.split("-")[1].lower() for k, v in likely.items()
               if k.split("-")[0] in languages and
               (k in languages or k.split("-")[1] != v.split("-")[1])}
    routes = {k.lower(): v.lower() for k, v in parents.items()
              if k.split("-")[0] in languages}
    return "\n".join(f"const {name} = <String,String>{compact(values)};"
                     for name, values in [("languageAliases", language),
                                          ("regionAliases", territory),
                                          ("scriptAliases", script),
                                          ("likelyScripts", scripts),
                                          ("localeParents", routes)])


def generate(offline):
    files = {}
    mapping = json.loads((ROOT / "tool/cldr_units.json").read_text(encoding="utf-8"))
    with archive("cldr-core", offline) as core:
        def read(key):
            return json.load(core.extractfile("package/" + key + ".json"))

        def supplemental(key, name=None):
            return read("supplemental/" + key)["supplemental"][name or key]

        license_text = core.extractfile("package/LICENSE").read().decode()
        files["LICENSE-UNICODE"] = license_text
        available = set(read("availableLocales")["availableLocales"]["full"])
        parents = supplemental("parentLocales")["parentLocale"]
        defaults = read("defaultContent")["defaultContent"]
        systems = supplemental("numberingSystems")
        plurals = supplemental("plurals", "plurals-type-cardinal")
        files["lib/src/cldr/routing.dart"] = routing(
            available, parents, supplemental("likelySubtags"),
            supplemental("aliases", "metadata")["alias"])
    with archive("cldr-numbers-full", offline) as numbers:
        verify_license(numbers, license_text)
        formats = {tag: number_format(data, systems) for tag, data in locales(numbers, "numbers")}
    tables = {}
    groups = defaultdict(list)
    with archive("cldr-units-full", offline) as units:
        verify_license(units, license_text)
        for tag, data in locales(units, "units"):
            tables[tag] = patterns(data, mapping)
            groups[tag.split("-")[0]].append(tag)
    if available != tables.keys() or available != formats.keys():
        raise ValueError("Locale sets differ")
    rules = {}
    rule_for = {}
    samples = []
    for tag in sorted(available):
        locale = plural_locale(tag, parents, plurals)
        expressions = plurals.get(locale, {"pluralRule-count-other": ""})
        key = tuple((k.rsplit("-", 1)[1], v.split("@")[0].strip()) for k, v in expressions.items())
        if key not in rules:
            rules[key] = "cardinal" + str(len(rules))
            for k, v in expressions.items():
                for sample in re.findall(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])", " ".join(v.split("@")[1:])):
                    samples.append([tag, sample, k.rsplit("-", 1)[1]])
        rule_for[tag] = rules[key]
    files["lib/src/cldr/cardinals.dart"] = "import '../locale_data.dart';\n" + "\n".join(
        cardinal_source(name, key) for key, name in rules.items())
    owners = defaultdict(set)
    for tag, table in tables.items():
        owners[table].add(tag.split("-")[0])
    shared = {table: f"common{i}" for i, table in enumerate(sorted(
        table for table, langs in owners.items() if len(langs) > 1))}

    def declarations(index):
        return "".join(f"final {name}=PatternTable(r'''{table}''');\n"
                       for table, name in index.items())

    files["lib/src/cldr/common.dart"] = "import '../locale_data.dart';\n" + declarations(shared)
    for language, tags in sorted(groups.items()):
        local = {}
        lines = []
        common = False
        for tag in sorted(tags):
            table = tables[tag]
            if table in shared:
                name = shared[table]
                common = True
            else:
                name = local.setdefault(table, f"_table{len(local)}")
            lines.append(f"UnitLocale('{tag}', {formats[tag]}, {rule_for[tag]}, {name}),")
        imports = ["import '../src/locale_data.dart';", "import '../src/cldr/cardinals.dart';"]
        if common:
            imports.append("import '../src/cldr/common.dart';")
        files[f"lib/l10n/{language}.dart"] = "\n".join(
            imports + [f"final catalog = UnitLanguage('{language}', ["] + lines + ["]);", declarations(local)])
    print(f"{len(groups)} languages, {len(available)} locales, {len(mapping)} units, "
          f"{len(available)*len(mapping)} pairs, {len(owners)} unique tables, "
          f"{len(shared)} shared, {len(rules)} rules, {len(samples)} sample endpoints")
    return files, groups, samples, defaults


def validate(dart, directory, groups, samples, defaults):
    package = "package:typed_units_of_measurement"
    imports = [f"import '{package}/l10n/{key}.dart' as lang{index};"
               for index, key in enumerate(sorted(groups))]
    catalogs = ",".join(f"lang{i}.catalog" for i in range(len(groups)))
    script = directory / "validate.dart"
    script.write_text("\n".join(imports) + f"""
import '{package}/localization.dart';
void main() {{
  final all = UnitLocalizations([{catalogs}]);
  for (final tag in {compact(sorted(tag for tags in groups.values() for tag in tags))}) {{
    final data = all.lookup(tag);
    if (data == null || data.tag != tag) throw StateError(tag);
    for (final id in {compact(list(json.loads((ROOT/'tool/cldr_units.json').read_text(encoding='utf-8'))))}) {{
      if (UnitCatalog.standard.byId(id) == null) throw StateError(id);
      for (final width in UnitWidth.values) {{
        if (data.pattern(id, width, Cardinal.other) == null) throw StateError('$tag $id $width');
      }}
    }}
  }}
  for (final tag in {compact(defaults)}) {{
    final actual = all.lookup(tag)?.tag;
    final expected = tag.substring(0, tag.lastIndexOf('-'));
    if (actual != expected) throw StateError('$tag resolved to $actual instead of $expected');
  }}
  for (final sample in {compact(samples)}) {{
    final actual = all.lookup(sample.first)!.cardinal(sample[1]).name;
    if (actual != sample.last) throw StateError('$sample gave $actual');
  }}
}}
""", encoding="utf-8")
    subprocess.run([dart, str(script)], cwd=ROOT, check=True)
    print(f"Verified all widths, {len(defaults)} default-content tags and {len(samples)} plural samples")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dart", default="dart")
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    CACHE.mkdir(exist_ok=True, parents=True)
    files, groups, samples, defaults = generate(args.offline)
    with tempfile.TemporaryDirectory(dir=CACHE) as temporary:
        directory = Path(temporary)
        for name, contents in files.items():
            path = directory / name
            path.parent.mkdir(exist_ok=True, parents=True)
            path.write_text(contents, encoding="utf-8")
        subprocess.run([args.dart, "format", "--language-version=3.9", "--output=write",
                        "--show=none", str(directory / "lib")], check=True, cwd=ROOT)
        stale = [path for folder in ("lib/l10n", "lib/src/cldr")
                 for path in (ROOT / folder).glob("*.dart")
                 if path.relative_to(ROOT).as_posix() not in files]
        if stale:
            raise ValueError(f"Review obsolete catalogs: {stale}")
        size = 0
        for name in files:
            content = (directory / name).read_bytes()
            size += len(content)
            destination = ROOT / name
            if args.check:
                if content != destination.read_bytes():
                    raise ValueError(f"Stale file: {name}")
            else:
                destination.parent.mkdir(exist_ok=True, parents=True)
                destination.write_bytes(content)
        print(f"{size} generated bytes including Unicode license")
        if args.check:
            validate(args.dart, directory, groups, samples, defaults)


if __name__ == "__main__":
    main()
