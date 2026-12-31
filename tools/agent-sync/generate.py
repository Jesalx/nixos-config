# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
"""Translates the Claude Code configuration for Codex, Antigravity and opencode.

The sources are in dotfiles/claude/, including files that git ignores, plus the settings
that only Antigravity needs in dotfiles/antigravity/. The output goes to
dotfiles/generated/ and holds absolute paths, so each machine generates its own. An
invalid source stops the run before anything is written, unless git ignores it: then it
is private to this machine, and is skipped with a warning.
"""

import glob
import json
import re
import shutil
import subprocess
import sys
from itertools import takewhile
from pathlib import Path

DOTFILES = Path(__file__).resolve().parents[2] / "dotfiles"

# Claude Code tool to Antigravity tools. An empty list has no equivalent.
# Antigravity subagents cannot open URLs, so WebFetch falls back to search.
AGY_TOOLS = {
    "Read": ["read_file"],
    "Grep": ["read_file"],
    "Glob": ["read_file"],
    "Edit": ["edit_file"],
    "Write": ["write_file"],
    "Bash": ["run_command"],
    "WebSearch": ["search_web"],
    "WebFetch": ["search_web"],
    "LSP": [],
}
# Every agent needs these: skills and rules are files, and results are messages.
AGY_BASE_TOOLS = ["read_file", "send_message"]
AGY_MODELS = {"haiku": "flash_lite", "sonnet": "flash", "opus": "pro", "fable": "pro"}
# The last three are dropped, because losing them does not change what an agent does.
AGENT_KEYS = {
    "name",
    "description",
    "tools",
    "model",
    "omitClaudeMd",
    "color",
    "maxTurns",
    "effort",
}
# jj signs commits with a key in here, so Codex's sandbox must let it be read. The
# guard hook still blocks commands that name the directory.
CODEX_READABLE = {"~/.ssh/**"}
# Extending :workspace drops its protection of these paths. A Git hook or config
# written here would run outside the sandbox. The rest of .git stays writable for jj.
CODEX_PROTECTED = [".git/hooks", ".git/config", ".codex", ".agents"]
OPENAI_YAML = """\
policy:
  allow_implicit_invocation: false
"""


class SourceError(Exception):
    """A source file that cannot be translated."""


def warn(message):
    print(f"warning: {message}", file=sys.stderr)


def scalar(path, value):
    if value.startswith("*"):
        raise SourceError(
            f"{path}: quote {value}, because YAML reads a leading * as an alias"
        )
    if len(value) > 1 and value[0] == value[-1] and value[0] in "\"'":
        return value[1:-1]
    return value


def parse(path):
    """Splits a Markdown file into its frontmatter and body.

    Reads the YAML these files use: scalars, block scalars and lists of scalars.
    Deeper nesting, such as a skill's hooks, is skipped.
    """
    text = path.read_text()
    if not text.startswith("---\n"):
        return {}, text
    head, end, body = text[4:].partition("\n---\n")
    if not end:
        raise SourceError(f"{path}: frontmatter is not closed")
    meta = {}
    key = None
    block = False
    for line in head.splitlines():
        if not line.strip() or line.lstrip().startswith("#") and not block:
            continue
        if match := re.match(r"([\w-]+):\s*(.*)$", line):
            key, value = match[1], match[2].strip()
            block = value in (">", ">-", "|", "|-")
            meta[key] = "" if block else scalar(path, value)
        elif key is None:
            raise SourceError(f"{path}: cannot read frontmatter line: {line}")
        elif not block and (item := re.match(r"\s*-\s+(.*)$", line)):
            if not isinstance(meta[key], list):
                meta[key] = []
            meta[key].append(scalar(path, item[1].strip()))
        elif isinstance(meta[key], str):
            meta[key] = f"{meta[key]} {line.strip()}".strip()
    return meta, body.lstrip("\n")


def load(paths, read):
    """Reads each source with read(path), which raises SourceError on a bad one."""
    sources = []
    for path in sorted(paths):
        try:
            sources.append((path, *read(path)))
        except SourceError as error:
            ignored = ["git", "-C", path.parent, "check-ignore", "-q", path.name]
            if subprocess.run(
                ignored, check=False, stderr=subprocess.DEVNULL
            ).returncode:
                raise
            warn(f"{error}, so it was skipped")
    return sources


def as_list(value):
    return value if isinstance(value, list) else [value]


def quote(value):
    """Quotes a string for TOML, YAML and Starlark, which all accept this form."""
    return json.dumps(value, ensure_ascii=False)


def read_rule(path):
    meta, body = parse(path)
    globs = [glob for glob in as_list(meta.get("paths", [])) if glob]
    if path.read_text().startswith("---\n") and not globs:
        raise SourceError(f"{path}: has frontmatter but no paths:")
    return globs, body.strip()


def read_skill(path):
    meta, body = parse(path)
    # Claude Code falls back to the directory name, but Codex requires the key.
    if meta.get("name") != path.parent.name:
        raise SourceError(f"{path}: name: is missing or does not match the directory")
    return meta, body


def read_agent(path):
    meta, body = parse(path)
    for key in ("name", "description"):
        if not meta.get(key):
            raise SourceError(f"{path}: {key}: is missing")
    return meta, body


def load_skills(dotfiles):
    skills = load((dotfiles / "claude/skills").glob("*/SKILL.md"), read_skill)
    return {path.parent: meta for path, meta, _ in skills}


def instructions(dotfiles, home):
    """Inlines the universal rules, and lists the others by the files they cover."""
    sections = [(dotfiles / "claude/CLAUDE.md").read_text().strip()]
    index = []
    for path, globs, body in load((dotfiles / "claude/rules").glob("*.md"), read_rule):
        if globs:
            patterns = ", ".join(f"`{glob}`" for glob in globs)
            index.append(f"- `{home}/.agents/rules/{path.name}`: {patterns}")
        else:
            sections.append(body)
    sections.append(
        "# Rules for Specific Files\n\n"
        "Each rule file below covers the files that match its patterns. Before you\n"
        "write, change or review a matching file, read the rule file in full with your\n"
        "file-reading tool and follow it. Read each one once per session.\n\n"
        + "\n".join(index)
    )
    return "\n\n".join(sections) + "\n"


def load_agents(dotfiles, skills):
    forked = {}
    for directory, meta in skills.items():
        if meta.get("context") == "fork":
            forked.setdefault(meta.get("agent"), []).append(directory.name)
    agents = []
    for path, meta, body in load((dotfiles / "claude/agents").glob("*.md"), read_agent):
        for key in meta.keys() - AGENT_KEYS:
            warn(f"{path.name}: `{key}` has no translation, so it was dropped")
        # Only Claude Code sends a forked skill to its agent by itself.
        if names := forked.pop(meta["name"], None):
            meta["description"] += (
                " Always delegate these skills to it instead of running them yourself: "
                + ", ".join(f"`{name}`" for name in names)
                + ". Give it the path to the skill's SKILL.md and the user's full request."
            )
        meta["tools"] = agent_tools(path.name, meta.get("tools"))
        agents.append((meta, body))
    for agent, names in forked.items():
        warn(
            f"{', '.join(names)}: no file for `agent: {agent}`, so only Claude Code forks it"
        )
    return agents


def agent_tools(source, value):
    """Lists the Claude Code tools an agent may use, or None if it may use all."""
    if not value:
        return None
    tools = []
    for name, limit in re.findall(r"([\w-]+)(\([^)]*\))?", ",".join(as_list(value))):
        if limit:
            warn(f"{source}: {name}{limit} was widened to all of {name}")
        tools.append(name)
    return tools


def agy_agent(meta, body):
    names = list(AGY_TOOLS) if meta["tools"] is None else meta["tools"]
    tools = set(AGY_BASE_TOOLS)
    for name in names:
        if name.startswith("mcp__"):
            tools.add("call_mcp_tool")
        elif name in AGY_TOOLS:
            tools.update(AGY_TOOLS[name])
        else:
            warn(f"{meta['name']}: Antigravity has no equivalent of the {name} tool")
    if "run_command" in tools:
        tools.add("manage_task")
    lines = [
        "---",
        f"name: {quote(meta['name'])}",
        f"description: {quote(meta['description'])}",
        "mainAgent: false",
        "subagent: true",
    ]
    model = meta.get("model", "inherit")
    if model in AGY_MODELS:
        lines.append(f"model: {AGY_MODELS[model]}")
    elif model != "inherit":
        warn(f"{meta['name']}: no Antigravity model for {model}, so it inherits one")
    lines += ["tools:", *(f"  - {tool}" for tool in sorted(tools))]
    if meta.get("omitClaudeMd") == "true":
        lines.append("inheritCustomizations: false")
    return "\n".join([*lines, "---", "", body])


def codex_agent(meta, body):
    # The model is left out because Codex has no equivalent of Claude's tiers.
    lines = [
        f"name = {quote(meta['name'])}",
        f"description = {quote(meta['description'])}",
        f"developer_instructions = {quote(body)}",
    ]
    # Codex reads files through the shell, so only an agent without either loses it.
    tools = set(meta["tools"] or ["Bash"])
    if not tools & {"Bash", "Read", "Grep", "Glob"}:
        lines += ["", "[features]", "shell_tool = false"]
    elif "Bash" not in tools:
        warn(f"{meta['name']}: Codex cannot limit its tools, so it can run any command")
    return "\n".join(lines) + "\n"


def permissions(settings, decision):
    """Splits permission patterns into shell commands and file paths."""
    commands, files = [], []
    for entry in settings["permissions"][decision]:
        # Claude Code also accepts relative Read() paths, which have no translation.
        match = re.fullmatch(r"(Bash|Read(?=\((?://|~/)))\((.+)\)", entry)
        if not match:
            raise SourceError(
                f"settings.json: cannot translate {decision} rule {entry}"
            )
        (commands if match[1] == "Bash" else files).append(match[2])
    return commands, files


def prefix(command):
    """Returns the words before the first wildcard, and whether they say it all."""
    words = command.removesuffix(" *").split()
    fixed = tuple(takewhile(lambda word: "*" not in word, words))
    return fixed, len(fixed) == len(words)


def prefix_rule(words, decision):
    pattern = ", ".join(quote(word) for word in words)
    return f'prefix_rule(pattern = [{pattern}], decision = "{decision}")\n'


def translate_permissions(dotfiles, home):
    settings = json.loads((dotfiles / "claude/settings.json").read_text())
    deny, files = permissions(settings, "deny")
    ask, ask_files = permissions(settings, "ask")
    if ask_files:
        raise SourceError("settings.json: Read() rules in ask have no translation")

    # A prefix cannot express a wildcard inside a command. Such a deny is left to the
    # guard hook. Such an ask is widened, because asking too often is safe.
    denied = [words for words, exact in map(prefix, deny) if exact]
    asked = list(dict.fromkeys(words for words, _ in map(prefix, ask)))

    agy = json.loads((dotfiles / "antigravity/settings.base.json").read_text())
    rules = agy["permissions"]
    # Antigravity expands neither ~ nor globs here, and denies a directory whole.
    paths = {
        p: f"{home}{p[1:].removesuffix('/**')}" for p in files if p.startswith("~/")
    }
    rules["deny"] = [
        *(f"command({' '.join(words)})" for words in denied),
        *(f"read_file({path})" for path in paths.values()),
    ]
    rules["ask"] = [*(f"command({' '.join(words)})" for words in asked), *rules["ask"]]

    codex = [
        'default_permissions = "shared"',
        "",
        "[permissions.shared]",
        'extends = ":workspace"',
        "",
        "[permissions.shared.filesystem]",
        *(
            f'{quote(path)} = "deny"'
            for pattern, path in paths.items()
            if pattern not in CODEX_READABLE
        ),
        "",
        '[permissions.shared.filesystem.":workspace_roots"]',
        *(f'{quote(p[2:])} = "deny"' for p in files if p.startswith("//")),
        *(f'{quote(path)} = "read"' for path in CODEX_PROTECTED),
        "",
        # By default Codex sees only the names of skills when it picks one.
        "[features]",
        "omit_skill_descriptions = false",
    ]
    return {
        "antigravity/settings.json": json.dumps(agy, indent=2) + "\n",
        "codex/shared.config.toml": "\n".join(codex) + "\n",
        "codex/shared.rules": "".join(
            [prefix_rule(words, "forbidden") for words in denied]
            + [prefix_rule(words, "prompt") for words in asked]
        ),
    }


def guard_hook(tool, matcher):
    """Runs guard.py before each call to a tool that the matcher names."""
    # Both tools run the command if a hook fails, unless it blocks in their own way.
    failure = {
        "codex": "exit 2",
        "agy": """echo '{"decision": "deny", "reason": "guard.py failed. Ask the user."}'""",
    }
    handler = {
        "type": "command",
        "command": f"python3 ~/.agents/guard.py {tool} || {failure[tool]}",
        "timeout": 10,
    }
    return {"PreToolUse": [{"matcher": matcher, "hooks": [handler]}]}


def copied_skills(skills):
    """Points other tools at their copy, and stops Codex from invoking some skills."""
    output = {}
    for directory, meta in skills.items():
        root = f"skills/{directory.name}"
        for name in glob.iglob(
            "**", root_dir=directory, recursive=True, include_hidden=True
        ):
            content = directory / name
            if not content.is_file():
                continue
            if content.suffix == ".md":
                text = content.read_text()
                content = text.replace("~/.claude/skills/", "~/.agents/skills/")
            output[f"{root}/{name}"] = content
        if meta.get("disable-model-invocation") == "true":
            output[f"{root}/agents/openai.yaml"] = OPENAI_YAML
    return output


def build(dotfiles, home):
    """Maps each path under generated/ to its text, or to the file to copy there."""
    skills = load_skills(dotfiles)
    output = {"AGENTS.md": instructions(dotfiles, home), **copied_skills(skills)}
    for meta, body in load_agents(dotfiles, skills):
        output[f"antigravity/agents/{meta['name']}.md"] = agy_agent(meta, body)
        output[f"codex/agents/{meta['name']}.toml"] = codex_agent(meta, body)
    codex_hooks = {"hooks": guard_hook("codex", "^Bash$")}
    agy_hooks = {"guard": guard_hook("agy", "run_command|read_file")}
    output["codex/hooks.json"] = json.dumps(codex_hooks, indent=2) + "\n"
    output["antigravity/hooks.json"] = json.dumps(agy_hooks, indent=2) + "\n"
    return output | translate_permissions(dotfiles, home)


def write(output, dotfiles):
    root = dotfiles / "generated"
    # In reverse, a directory comes after its contents, so it is empty by then.
    for path in sorted(root.rglob("*"), reverse=True):
        if path.is_dir():
            if not any(path.iterdir()):
                path.rmdir()
        elif str(path.relative_to(root)) not in output:
            path.unlink()
    for name, content in output.items():
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        if isinstance(content, Path):
            # The mode is copied too, so an earlier copy can be read-only.
            path.unlink(missing_ok=True)
            shutil.copy(content, path)
        else:
            path.write_text(content)


def main():
    try:
        output = build(DOTFILES, Path.home())
    except SourceError as error:
        sys.exit(f"error: {error}")
    write(output, DOTFILES)
    print(f"wrote {len(output)} files to {DOTFILES / 'generated'}")


if __name__ == "__main__":
    main()
