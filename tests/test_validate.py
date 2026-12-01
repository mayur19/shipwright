"""Tests for tests/validate.py — the portable-skill linter.

Run: python3 -m unittest discover -s tests
"""

import json
import shutil
import tempfile
import unittest
from pathlib import Path

import validate

GOOD_FRONTMATTER = """---
name: {name}
description: Use when the user wants to do a thing. Does the thing safely.
license: MIT
metadata:
  version: "0.1.0"
---

# Title

Body.
"""


class SkillValidationTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        (self.root / "skills").mkdir()

    def tearDown(self):
        shutil.rmtree(self.root)

    def write_skill(self, dirname, text=None):
        d = self.root / "skills" / dirname
        d.mkdir(parents=True, exist_ok=True)
        (d / "SKILL.md").write_text(
            text if text is not None else GOOD_FRONTMATTER.format(name=dirname)
        )
        return d

    def errors(self):
        return validate.validate_skills(self.root / "skills")

    def test_valid_skill_passes(self):
        self.write_skill("good-skill")
        self.assertEqual(self.errors(), [])

    def test_missing_skill_md(self):
        (self.root / "skills" / "empty").mkdir()
        self.assertTrue(any("missing SKILL.md" in e for e in self.errors()))

    def test_name_must_match_directory(self):
        self.write_skill("dir-name", GOOD_FRONTMATTER.format(name="other-name"))
        self.assertTrue(any("must match directory" in e for e in self.errors()))

    def test_name_charset_rules(self):
        for bad in ["Bad-Name", "bad--name", "-bad", "bad-", "bad_name"]:
            with self.subTest(bad=bad):
                errs = validate.check_name(bad)
                self.assertTrue(errs, f"{bad} should be rejected")

    def test_name_length_limit(self):
        self.assertTrue(validate.check_name("a" * 65))
        self.assertEqual(validate.check_name("a" * 64), [])

    def test_description_required_and_limited(self):
        self.write_skill("no-desc", "---\nname: no-desc\n---\nbody\n")
        self.assertTrue(any("description" in e for e in self.errors()))
        long_desc = "x" * 1025
        self.write_skill(
            "long-desc", f"---\nname: long-desc\ndescription: {long_desc}\n---\nb\n"
        )
        self.assertTrue(any("1024" in e for e in self.errors()))

    def test_non_portable_frontmatter_key_rejected(self):
        self.write_skill(
            "tool-specific",
            "---\nname: tool-specific\ndescription: Use when x.\n"
            "disable-model-invocation: true\n---\nb\n",
        )
        self.assertTrue(any("non-portable" in e for e in self.errors()))

    def test_body_line_limit(self):
        body = "line\n" * 501
        self.write_skill(
            "too-long", f"---\nname: too-long\ndescription: Use when x.\n---\n{body}"
        )
        self.assertTrue(any("500 lines" in e for e in self.errors()))

    def test_broken_relative_reference(self):
        self.write_skill(
            "broken-ref",
            "---\nname: broken-ref\ndescription: Use when x.\n---\n"
            "See [ref](references/missing.md).\n",
        )
        self.assertTrue(any("missing.md" in e for e in self.errors()))

    def test_existing_relative_reference_ok(self):
        d = self.write_skill(
            "good-ref",
            "---\nname: good-ref\ndescription: Use when x.\n---\n"
            "See [ref](references/here.md).\n",
        )
        (d / "references").mkdir()
        (d / "references" / "here.md").write_text("ok")
        self.assertEqual(self.errors(), [])

    def test_link_escaping_skill_dir_rejected(self):
        self.write_skill("other")
        self.write_skill(
            "escaper",
            "---\nname: escaper\ndescription: Use when x.\n---\n"
            "See [other](../other/SKILL.md).\n",
        )
        self.assertTrue(any("outside the skill" in e for e in self.errors()))

    def test_tool_specific_tool_names_flagged(self):
        self.write_skill(
            "vendor-tools",
            "---\nname: vendor-tools\ndescription: Use when x.\n---\n"
            "Call AskUserQuestion then WebSearch.\n",
        )
        self.assertTrue(any("tool-specific" in e for e in self.errors()))


class ManifestValidationTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())

    def tearDown(self):
        shutil.rmtree(self.root)

    def write_json(self, rel, data):
        p = self.root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(data))

    def write_all(self, claude_name="shipwright", market_plugin="shipwright"):
        self.write_json(
            ".claude-plugin/plugin.json",
            {"name": claude_name, "version": "0.1.0", "description": "d",
             "author": {"name": "a"}, "license": "MIT"},
        )
        self.write_json(
            ".claude-plugin/marketplace.json",
            {"name": "shipwright", "owner": {"name": "a"},
             "plugins": [{"name": market_plugin, "source": "./"}]},
        )
        self.write_json(
            "plugin.json",
            {"name": "shipwright", "version": "0.1.0", "description": "d"},
        )
        self.write_json(
            ".agents/plugins/marketplace.json",
            {"name": "shipwright",
             "plugins": [{"name": "shipwright", "source": "./",
                          "policy": {"installation": "AVAILABLE"},
                          "category": "Productivity"}]},
        )

    def test_consistent_manifests_pass(self):
        self.write_all()
        self.assertEqual(validate.validate_manifests(self.root), [])

    def test_marketplace_plugin_name_must_match(self):
        self.write_all(market_plugin="other")
        self.assertTrue(
            any("does not match" in e for e in validate.validate_manifests(self.root))
        )

    def test_versions_must_agree(self):
        self.write_all()
        self.write_json(
            "plugin.json",
            {"name": "shipwright", "version": "0.2.0", "description": "d"},
        )
        self.assertTrue(
            any("version" in e for e in validate.validate_manifests(self.root))
        )

    def test_missing_manifest_reported(self):
        self.assertTrue(validate.validate_manifests(self.root))


if __name__ == "__main__":
    unittest.main()
