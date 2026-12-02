import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile


def main():
    parser = argparse.ArgumentParser(description="Package the Windows Release build")
    parser.add_argument("output_directory", type=Path)
    args = parser.parse_args()

    project = Path(__file__).resolve().parents[1]
    build = project / "src" / "默写助手" / "bin" / "Release"
    examples = sorted((project / "examples").glob("*.txt"))
    files = {
        "默写助手.exe": build / "默写助手.exe",
        "默写助手.exe.config": build / "默写助手.exe.config",
        "使用说明.txt": project / "docs" / "usage.md",
    }
    for example in examples:
        files[f"examples/{example.name}"] = example

    args.output_directory.mkdir(parents=True, exist_ok=True)
    destination = args.output_directory / "dictation-assistant-windows.zip"
    with TemporaryDirectory(dir=args.output_directory) as temporary_directory:
        draft = Path(temporary_directory) / destination.name
        with ZipFile(draft, "w", compression=ZIP_DEFLATED) as archive:
            for name, path in files.items():
                archive.write(path, name)
        draft.replace(destination)
    print(destination)


if __name__ == "__main__":
    main()
