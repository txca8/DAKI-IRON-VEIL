import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from check_native_manifest import ManifestError, validate_manifest  # noqa: E402


class NativeManifestTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        (self.root / "native" / "bin").mkdir(parents=True)
        (self.root / "project.godot").write_text(
            'config/features=PackedStringArray("4.7", "Mobile")\n', encoding="utf-8"
        )
        self.write_manifest()

    def tearDown(self):
        self.temp.cleanup()

    def write_manifest(self, minimum="4.5", entries=None):
        if entries is None:
            entries = {
                "linux.x86_64": "libdaki_native.linux.template_release.x86_64.so",
                "windows.x86_64": "libdaki_native.windows.template_release.x86_64.dll",
                "android.arm64": "libdaki_native.android.template_release.arm64.so",
                "android.x86_64": "libdaki_native.android.template_release.x86_64.so",
            }
        lines = [
            "[configuration]",
            'entry_symbol="daki_native_init"',
            f'compatibility_minimum="{minimum}"',
            "",
            "[libraries]",
        ]
        lines.extend(
            f'{key}="res://native/bin/{value}"'
            for key, value in entries.items()
        )
        manifest = self.root / "native" / "bin" / "daki_native.gdextension"
        manifest.write_text("\n".join(lines) + "\n", encoding="utf-8")
        for value in entries.values():
            (self.root / "native" / "bin" / value).write_bytes(b"fixture")

    def test_accepts_all_current_targets(self):
        result = validate_manifest(self.root, ["linux", "windows", "android"])
        self.assertEqual(
            result,
            ["android.arm64", "android.x86_64", "linux.x86_64", "windows.x86_64"],
        )

    def test_rejects_missing_required_architecture(self):
        self.write_manifest(
            entries={
                "android.arm64": "libdaki_native.android.template_release.arm64.so"
            }
        )
        with self.assertRaisesRegex(ManifestError, "missing required selector"):
            validate_manifest(self.root, ["android"])

    def test_rejects_missing_binary(self):
        (self.root / "native" / "bin" /
         "libdaki_native.linux.template_release.x86_64.so").unlink()
        with self.assertRaisesRegex(ManifestError, "missing library"):
            validate_manifest(self.root, ["linux"])

    def test_rejects_newer_minimum_version(self):
        self.write_manifest(minimum="4.8")
        with self.assertRaisesRegex(ManifestError, "newer than project"):
            validate_manifest(self.root, ["linux"])

    def test_rejects_web_or_unknown_selector(self):
        self.write_manifest(
            entries={
                "web.wasm32": "libdaki_native.web.template_release.wasm32.wasm"
            }
        )
        with self.assertRaisesRegex(ManifestError, "Unsupported"):
            validate_manifest(self.root, ["linux"])

    def test_rejects_path_traversal(self):
        self.write_manifest(entries={"linux.x86_64": "../../outside.so"})
        with self.assertRaisesRegex(ManifestError, "Path traversal"):
            validate_manifest(self.root, ["linux"])


if __name__ == "__main__":
    unittest.main()
