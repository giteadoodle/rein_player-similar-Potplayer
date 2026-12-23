import contextlib
import io
import json
import sys

import argostranslate.package
import argostranslate.translate


def _installed_pairs():
    return [
        {
            "from": package.from_code,
            "to": package.to_code,
            "from_name": package.from_name,
            "to_name": package.to_name,
        }
        for package in argostranslate.package.get_installed_packages()
        if package.type == "translate"
    ]


def _install_pair(from_code, to_code):
    packages = argostranslate.package.get_available_packages()
    direct = next(
        (
            item
            for item in packages
            if item.from_code == from_code and item.to_code == to_code
        ),
        None,
    )
    if direct is not None:
        direct.install()
        return

    for pivot in ("en", "es", "fr", "de"):
        if pivot in (from_code, to_code):
            continue
        first = next(
            (
                item
                for item in packages
                if item.from_code == from_code and item.to_code == pivot
            ),
            None,
        )
        second = next(
            (
                item
                for item in packages
                if item.from_code == pivot and item.to_code == to_code
            ),
            None,
        )
        if first is not None and second is not None:
            first.install()
            second.install()
            return

    raise RuntimeError(
        f"No offline Argos language path is available for {from_code} → {to_code}."
    )


def _run(payload):
    action = payload.get("action")
    if action == "list":
        with contextlib.redirect_stdout(io.StringIO()):
            argostranslate.package.update_package_index()
            available = argostranslate.package.get_available_packages()
        installed = _installed_pairs()
        return {
            "installed": installed,
            "available": [
                {
                    "from": item.from_code,
                    "to": item.to_code,
                    "from_name": item.from_name,
                    "to_name": item.to_name,
                }
                for item in available
                if item.type == "translate"
            ],
        }
    if action == "translate":
        from_code = payload["from"]
        to_code = payload["to"]
        texts = payload["texts"]
        if not isinstance(texts, list) or not all(
            isinstance(text, str) for text in texts
        ):
            raise ValueError("The translation input must be a list of strings.")
        installed = _installed_pairs()
        if not any(
            item["from"] == from_code and item["to"] == to_code
            for item in installed
        ):
            with contextlib.redirect_stdout(io.StringIO()):
                argostranslate.package.update_package_index()
                _install_pair(from_code, to_code)
        with contextlib.redirect_stdout(io.StringIO()):
            translated = [
                argostranslate.translate.translate(text, from_code, to_code)
                for text in texts
            ]
        return {"texts": translated}
    raise ValueError("Unsupported Argos helper action.")


def main():
    try:
        payload = json.load(sys.stdin)
        with contextlib.redirect_stdout(io.StringIO()):
            result = _run(payload)
        print(json.dumps({"ok": True, "result": result}, ensure_ascii=False))
    except Exception as error:
        print(json.dumps({"ok": False, "error": str(error)}, ensure_ascii=False))
        sys.exit(2)


if __name__ == "__main__":
    main()
