#!/usr/bin/env python3
import argparse
import json
import os
import re
import sys
import tempfile
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
STATUS = 0


def config_target_dir() -> Path:
    if sys.platform == "win32":
        local_appdata = os.environ.get("LOCALAPPDATA")
        if local_appdata:
            return Path(local_appdata)

        return Path.home() / "AppData" / "Local"

    return Path.home() / ".config"


def install_dir(source_dir: Path, target_dir: Path) -> None:
    global STATUS

    if not source_dir.is_dir():
        print(f"Source directory not found at {source_dir}", file=sys.stderr)
        STATUS = 1
        return

    target_dir.mkdir(parents=True, exist_ok=True)

    for item in sorted(source_dir.iterdir(), key=lambda path: path.name):
        if not item.exists():
            continue

        name = item.name
        target = target_dir / name

        if target.is_symlink():
            link_target = os.readlink(target)
            if link_target == str(item):
                print(f"Symlink already exists for {name}")
                continue

            print(
                f"Conflicting symlink at {target}; remove it manually", file=sys.stderr
            )
            STATUS = 1
            continue
        elif target.exists():
            print(
                f"{target} already exists and is not a symlink; skipping",
                file=sys.stderr,
            )
            STATUS = 1
            continue

        os.symlink(str(item), str(target), target_is_directory=item.is_dir())
        print(f"Created symlink {target} -> {item}")


def install_file(source_file: Path, target: Path) -> None:
    global STATUS

    if not source_file.is_file():
        print(f"Source file not found at {source_file}", file=sys.stderr)
        STATUS = 1
        return

    target.parent.mkdir(parents=True, exist_ok=True)

    if target.is_symlink():
        link_target = os.readlink(target)
        if link_target == str(source_file):
            print(f"Symlink already exists for {target.name}")
            return

        print(f"Conflicting symlink at {target}; remove it manually", file=sys.stderr)
        STATUS = 1
        return
    elif target.exists():
        print(
            f"{target} already exists and is not a symlink; skipping",
            file=sys.stderr,
        )
        STATUS = 1
        return

    os.symlink(str(source_file), str(target))
    print(f"Created symlink {target} -> {source_file}")


def load_json_object(path: Path) -> dict:
    try:
        data = json.loads(path.read_text(encoding="utf-8-sig"))
    except ValueError as error:
        raise ValueError(f"Invalid JSON in {path}: {error}") from error
    if not isinstance(data, dict):
        raise ValueError(f"Expected a JSON object in {path}")
    return data


def sync_foundry(*, required: bool) -> None:
    target = Path.home() / ".pi" / "agent" / "models.json"
    if target.is_symlink():
        raise ValueError(f"Refusing to replace symlink at {target}")

    config = load_json_object(target) if target.exists() else {}
    providers = config.setdefault("providers", {})
    if not isinstance(providers, dict):
        raise ValueError(f"Expected a providers object in {target}")
    current = providers.get("azure-foundry", {})
    if not isinstance(current, dict):
        raise ValueError(f"Expected an azure-foundry object in {target}")

    endpoint = os.environ.get("AZURE_FOUNDRY_ENDPOINT") or current.get("baseUrl")
    if not endpoint:
        if required:
            raise ValueError("Set AZURE_FOUNDRY_ENDPOINT to your Foundry endpoint")
        print("Skipping Azure Foundry: no endpoint configured")
        return
    if not isinstance(endpoint, str) or not re.fullmatch(
        r"https://[a-zA-Z0-9.-]+(?::[0-9]+)?(?:/openai/v1)?/?", endpoint
    ):
        raise ValueError("Expected an HTTPS Foundry endpoint ending in /openai/v1 or /")
    base_url = endpoint.rstrip("/")
    if not base_url.endswith("/openai/v1"):
        base_url += "/openai/v1"

    source = SCRIPT_DIR / "pi" / "agent" / "azure-foundry.json"
    foundry = load_json_object(source)
    if not foundry.get("api") or foundry.get("apiKey") != "$AZURE_FOUNDRY_API_KEY":
        raise ValueError(f"Check api and the API key reference in {source}")
    models = foundry.get("models")
    if not isinstance(models, list) or not models:
        raise ValueError(f"Expected a non-empty models array in {source}")
    model_ids = set()
    for model in models:
        model_id = model.get("id") if isinstance(model, dict) else None
        if not isinstance(model_id, str) or not model_id.strip():
            raise ValueError(f"Each model in {source} needs a deployment ID")
        if model_id in model_ids:
            raise ValueError(f"Duplicate deployment ID {model_id} in {source}")
        model_ids.add(model_id)

    foundry["baseUrl"] = base_url
    if current == foundry:
        print("Azure Foundry models are up to date")
        return
    providers["azure-foundry"] = foundry

    # Write beside the target and close the file before replacing it on Windows.
    target.parent.mkdir(parents=True, exist_ok=True)
    temporary = tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=target.parent, delete=False
    )
    try:
        with temporary:
            json.dump(config, temporary, indent="\t", ensure_ascii=False, allow_nan=False)
            temporary.write("\n")
        os.replace(temporary.name, target)
    finally:
        Path(temporary.name).unlink(missing_ok=True)
    print(f"Synced {len(models)} Azure Foundry models to {target}")


def install_links() -> None:
    install_dir(SCRIPT_DIR / "config", config_target_dir())
    install_dir(SCRIPT_DIR / ".agents", Path.home() / ".agents")
    install_file(
        SCRIPT_DIR / "pi" / "agent" / "AGENTS.md",
        Path.home() / ".pi" / "agent" / "AGENTS.md",
    )
    install_file(
        Path.home() / ".pi" / "agent" / "AGENTS.md",
        Path.home() / ".agents" / "AGENTS.md",
    )
    install_dir(
        SCRIPT_DIR / "pi" / "agent" / "extensions",
        Path.home() / ".pi" / "agent" / "extensions",
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Install dotfiles and Pi models")
    parser.add_argument(
        "--foundry", action="store_true", help="Only sync Azure Foundry models for Pi"
    )
    args = parser.parse_args()
    if not args.foundry:
        install_links()
    try:
        sync_foundry(required=args.foundry)
    except (OSError, ValueError) as error:
        print(f"Azure Foundry sync failed: {error}", file=sys.stderr)
        return 1
    return STATUS


if __name__ == "__main__":
    sys.exit(main())
