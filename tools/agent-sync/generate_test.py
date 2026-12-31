"""Tests generate.py against small source trees."""

import contextlib
import io
import json
import subprocess
import tempfile
import tomllib
import unittest
from pathlib import Path

import generate

HOME = Path("/home/me")


class GenerateTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.dotfiles = Path(temporary.name)
        self.add("claude/CLAUDE.md", "# Global\n")
        self.add(
            "antigravity/settings.base.json",
            '{"permissions": {"ask": ["command(rm)"]}}',
        )
        self.permissions(deny=[], ask=[])

    def add(self, name, text):
        path = self.dotfiles / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def permissions(self, deny, ask):
        settings = {"permissions": {"deny": deny, "ask": ask}}
        self.add("claude/settings.json", json.dumps(settings))

    def build(self):
        return generate.build(self.dotfiles, HOME)

    def test_universal_rules_are_inlined_and_others_indexed(self):
        self.add("claude/rules/writing.md", "# Writing\n\nBe plain.\n")
        self.add("claude/rules/go.md", '---\npaths:\n  - "**/*.go"\n---\n\n# Go\n')
        text = self.build()["AGENTS.md"]
        self.assertIn("# Writing\n\nBe plain.", text)
        self.assertIn("- `/home/me/.agents/rules/go.md`: `**/*.go`", text)
        self.assertNotIn("# Go\n", text)

    def test_agent_is_translated_for_each_tool(self):
        self.add(
            "claude/agents/web.md",
            '---\nname: web\ndescription: Finds "x": y.\ntools: WebSearch\n'
            "model: sonnet\nomitClaudeMd: true\n---\n\nLook\\n it up.\n",
        )
        output = self.build()
        agy = output["antigravity/agents/web.md"]
        self.assertIn('description: "Finds \\"x\\": y."\n', agy)
        self.assertIn("model: flash\n", agy)
        self.assertIn("  - search_web\n", agy)
        self.assertNotIn("run_command", agy)
        self.assertIn("inheritCustomizations: false\n", agy)
        codex = tomllib.loads(output["codex/agents/web.toml"])
        self.assertEqual(codex["description"], 'Finds "x": y.')
        self.assertEqual(codex["developer_instructions"], "Look\\n it up.\n")
        self.assertFalse(codex["features"]["shell_tool"])

    def test_agent_that_reads_files_keeps_the_codex_shell(self):
        self.add(
            "claude/agents/a.md", "---\nname: a\ndescription: d\ntools: Read\n---\n"
        )
        self.assertNotIn("features", tomllib.loads(self.build()["codex/agents/a.toml"]))

    def test_forked_skill_is_named_in_its_agent(self):
        self.add("claude/agents/lean.md", "---\nname: lean\ndescription: Lean.\n---\n")
        self.add(
            "claude/skills/commit/SKILL.md",
            "---\nname: commit\ncontext: fork\nagent: lean\n---\n",
        )
        output = self.build()
        self.assertIn("`commit`", output["antigravity/agents/lean.md"])
        self.assertIn("`commit`", output["codex/agents/lean.toml"])

    def test_permissions_are_translated(self):
        self.permissions(
            deny=[
                "Bash(tf *)",
                "Bash(aws *secret *)",
                "Read(//**/.env)",
                "Read(~/.aws/**)",
            ],
            ask=["Bash(gh api *-X*)", "Bash(gh api *--method*)"],
        )
        output = self.build()
        agy = json.loads(output["antigravity/settings.json"])["permissions"]
        self.assertEqual(agy["deny"], ["command(tf)", "read_file(/home/me/.aws)"])
        self.assertEqual(agy["ask"], ["command(gh api)", "command(rm)"])
        self.assertEqual(
            output["codex/shared.rules"],
            'prefix_rule(pattern = ["tf"], decision = "forbidden")\n'
            'prefix_rule(pattern = ["gh", "api"], decision = "prompt")\n',
        )
        files = tomllib.loads(output["codex/shared.config.toml"])["permissions"][
            "shared"
        ]
        self.assertEqual(files["filesystem"]["/home/me/.aws"], "deny")
        self.assertEqual(files["filesystem"][":workspace_roots"]["**/.env"], "deny")
        self.assertEqual(files["filesystem"][":workspace_roots"][".git/hooks"], "read")

    def test_codex_can_read_the_signing_key(self):
        self.permissions(deny=["Read(~/.ssh/**)"], ask=[])
        output = self.build()
        self.assertNotIn(".ssh", output["codex/shared.config.toml"])
        self.assertIn("read_file(/home/me/.ssh)", output["antigravity/settings.json"])

    def test_invalid_sources_are_rejected(self):
        cases = {
            "claude/rules/empty.md": "---\npaths:\n---\n",
            "claude/rules/old.md": '---\ntrigger: glob\nglobs: "**/*.go"\n---\n',
            "claude/rules/alias.md": "---\npaths: **/*.go\n---\n",
            "claude/skills/nameless/SKILL.md": "---\ndescription: d\n---\n",
            "claude/skills/x/SKILL.md": "---\nname: y\n---\n",
            "claude/agents/x.md": "---\nname: x\n---\n",
        }
        for name, text in cases.items():
            with self.subTest(name):
                self.add(name, text)
                with self.assertRaises(generate.SourceError):
                    self.build()
                (self.dotfiles / name).unlink()
        for rule in ("WebFetch(domain:x)", "Read(./secret)"):
            with self.subTest(rule):
                self.permissions(deny=[rule], ask=[])
                with self.assertRaises(generate.SourceError):
                    self.build()

    def warnings(self):
        with contextlib.redirect_stderr(io.StringIO()) as stderr:
            self.build()
        return stderr.getvalue()

    def test_ignored_sources_are_skipped_when_invalid(self):
        subprocess.run(["git", "init", "-q", self.dotfiles], check=True)
        self.add("claude/skills/a/SKILL.md", "---\nname: b\n---\n")
        with self.assertRaises(generate.SourceError):
            self.build()
        self.add(".gitignore", "claude/skills/a/\n")
        self.assertIn(
            "does not match the directory, so it was skipped", self.warnings()
        )

    def test_lost_limits_are_reported(self):
        self.add(
            "claude/agents/r.md", "---\nname: r\ndescription: d\ntools: Read\n---\n"
        )
        self.add(
            "claude/skills/b/SKILL.md",
            "---\nname: b\ncontext: fork\nagent: laen\n---\n",
        )
        warnings = self.warnings()
        self.assertIn("r: Codex cannot limit its tools", warnings)
        self.assertIn("b: no file for `agent: laen`", warnings)

    def test_block_scalar_keeps_its_bullets(self):
        self.add(
            "claude/agents/a.md",
            "---\nname: a\ndescription: >-\n  Does:\n  - one\n  # two\n---\n",
        )
        codex = tomllib.loads(self.build()["codex/agents/a.toml"])
        self.assertEqual(codex["description"], "Does: - one # two")

    def test_write_removes_stale_files_and_directories(self):
        self.add("generated/codex/agents/old.toml", "")
        self.add("generated/skills/old/scripts/run.sh", "")
        generate.write({"codex/agents/new.toml": "x"}, self.dotfiles)
        root = self.dotfiles / "generated"
        self.assertEqual(
            {str(path.relative_to(root)) for path in root.rglob("*")},
            {"codex", "codex/agents", "codex/agents/new.toml"},
        )

    def test_skills_are_copied_and_adapted(self):
        source = (
            "---\nname: a\ndisable-model-invocation: true\n---\n"
            "Run ~/.claude/skills/a/run.sh\n"
        )
        self.add("claude/skills/a/SKILL.md", source)
        self.add("claude/skills/a/run.sh", "true\n")
        (self.dotfiles / "claude/skills/a/run.sh").chmod(0o755)
        self.add("claude/skills/b/SKILL.md", "---\nname: b\n---\n")
        self.add("generated/skills/old/SKILL.md", "")
        (self.dotfiles / "claude/skills/b/data").write_text("")
        (self.dotfiles / "claude/skills/b/data").chmod(0o444)
        for _ in range(2):
            generate.write(self.build(), self.dotfiles)

        copies = self.dotfiles / "generated/skills"
        found = {str(p.relative_to(copies)) for p in copies.rglob("*") if p.is_file()}
        self.assertEqual(
            found,
            {"a/SKILL.md", "a/run.sh", "a/agents/openai.yaml", "b/SKILL.md", "b/data"},
        )
        self.assertIn("~/.agents/skills/a/run.sh", (copies / "a/SKILL.md").read_text())
        self.assertEqual((copies / "a/run.sh").stat().st_mode & 0o777, 0o755)
        self.assertEqual(
            (self.dotfiles / "claude/skills/a/SKILL.md").read_text(), source
        )
        self.assertFalse((self.dotfiles / "claude/skills/a/agents").exists())


if __name__ == "__main__":
    unittest.main()
