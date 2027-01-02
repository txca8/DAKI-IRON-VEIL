from __future__ import annotations

import stat
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parents[2] / "tools"
sys.path.insert(0, str(TOOLS_DIR))

import ci_supabase_credentials


class SupabaseCredentialsTests(unittest.TestCase):
    def test_render_config_contains_project_url_and_publishable_key(self) -> None:
        key = "sb_publishable_test-key_123"
        rendered = ci_supabase_credentials.render_config(key)
        self.assertIn('url="https://vfihcububjccjuqlkoci.supabase.co"', rendered)
        self.assertIn('publishable_key="sb_publishable_test-key_123"', rendered)
        self.assertNotIn("service_role", rendered)

    def test_rejects_missing_or_wrong_prefix(self) -> None:
        for value in ("", "public_test_key", "sb_publishable_"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                ci_supabase_credentials.render_config(value)

    def test_rejects_whitespace_and_control_characters(self) -> None:
        for value in ("sb_publishable_bad key", "sb_publishable_bad\nkey"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                ci_supabase_credentials.render_config(value)

    def test_writes_private_config_file(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            destination = Path(directory) / "supabase_credentials.cfg"
            ci_supabase_credentials.write_config("sb_publishable_test-key_123", destination)
            self.assertTrue(destination.is_file())
            self.assertEqual(stat.S_IMODE(destination.stat().st_mode), 0o600)
            self.assertIn("sb_publishable_test-key_123", destination.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
