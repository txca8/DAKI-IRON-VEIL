import json
import os
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LAUNCHER = ROOT / "deploy" / "linux" / "daki_server.sh"
SERVICE = ROOT / "deploy" / "linux" / "ionfall-server@.service"


class DedicatedServerLauncherTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)

    def tearDown(self):
        self.temp.cleanup()

    def base_env(self):
        env = os.environ.copy()
        env["IONFALL_SERVER_DIR"] = str(self.root)
        env["IONFALL_STOP_FILE"] = str(self.root / "runtime" / "stop")
        return env

    def test_launcher_has_valid_bash_syntax(self):
        result = subprocess.run(
            ["bash", "-n", str(LAUNCHER)],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_rejects_unsupported_map_before_starting_process(self):
        env = self.base_env()
        env["IONFALL_MAP"] = "unknown_map"
        result = subprocess.run(
            ["bash", str(LAUNCHER)],
            env=env,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 64)
        self.assertIn("unsupported map", result.stderr)

    def test_rejects_out_of_range_port_before_starting_process(self):
        env = self.base_env()
        env["IONFALL_PORT"] = "65536"
        result = subprocess.run(
            ["bash", str(LAUNCHER)],
            env=env,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 64)
        self.assertIn("between 1024 and 65535", result.stderr)

    def test_graceful_stop_and_argument_boundaries(self):
        server_bin = self.root / "ionfall_server.x86_64"
        server_bin.write_text(
            "#!/usr/bin/env python3\n"
            "import json, os, sys, time\n"
            "from pathlib import Path\n"
            "args = sys.argv[1:]\n"
            "Path(os.environ['FAKE_ARGS_FILE']).write_text(json.dumps(args), encoding='utf-8')\n"
            "stop_file = Path(args[args.index('--stop-file') + 1])\n"
            "Path(os.environ['FAKE_READY_FILE']).touch()\n"
            "deadline = time.monotonic() + 8.0\n"
            "while time.monotonic() < deadline and not stop_file.exists():\n"
            "    time.sleep(0.02)\n"
            "if not stop_file.exists():\n"
            "    raise SystemExit(9)\n"
            "Path(os.environ['FAKE_STOPPED_FILE']).touch()\n"
            "raise SystemExit(0)\n",
            encoding="utf-8",
        )
        server_bin.chmod(0o755)
        (self.root / "ionfall_server.pck").write_bytes(b"non-empty test package")

        env = self.base_env()
        env.update(
            {
                "IONFALL_PORT": "01024",
                "IONFALL_MAP": "airport",
                "IONFALL_MODE": "ctf",
                "IONFALL_BOTS": "03",
                "IONFALL_SERVER_NAME": "IONFALL QA Server One",
                "FAKE_ARGS_FILE": str(self.root / "args.json"),
                "FAKE_READY_FILE": str(self.root / "ready"),
                "FAKE_STOPPED_FILE": str(self.root / "stopped"),
            }
        )

        process = subprocess.Popen(
            ["bash", str(LAUNCHER)],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        deadline = time.monotonic() + 4.0
        while time.monotonic() < deadline and not (self.root / "ready").exists():
            if process.poll() is not None:
                stdout, stderr = process.communicate()
                self.fail(f"launcher exited early ({process.returncode})\n{stdout}\n{stderr}")
            time.sleep(0.02)

        self.assertTrue((self.root / "ready").exists(), "fake server did not start")
        process.terminate()
        stdout, stderr = process.communicate(timeout=5.0)

        self.assertEqual(process.returncode, 0, f"{stdout}\n{stderr}")
        self.assertTrue((self.root / "stopped").exists(), "stop file was not observed by server")
        self.assertFalse((self.root / "runtime" / "stop").exists(), "stale stop file was not removed")

        args = json.loads((self.root / "args.json").read_text(encoding="utf-8"))
        self.assertIn("--server", args)
        self.assertIn("--no-discovery", args)
        self.assertEqual(args[args.index("--port") + 1], "1024")
        self.assertEqual(args[args.index("--bots") + 1], "3")
        self.assertEqual(args[args.index("--name") + 1], "IONFALL QA Server One")

    def test_systemd_unit_is_valid_when_analyzer_is_available(self):
        analyzer = shutil.which("systemd-analyze")
        if analyzer is None:
            self.skipTest("systemd-analyze is not installed")
        result = subprocess.run(
            [analyzer, "verify", str(SERVICE)],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
