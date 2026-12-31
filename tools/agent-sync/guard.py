"""PreToolUse hook for Codex and Antigravity: enforces Claude's deny rules.

Usage: guard.py codex|agy, with the tool call as JSON on stdin. The rules come straight
from dotfiles/claude/settings.json, because the tools' own permissions cannot express
all of them. This reads the command's text, so it stops accidents, not deliberate
evasion. The hook command that generate.py writes blocks the call if this script fails.

Runs on the Python 3.9 that macOS ships, so it uses nothing newer.
"""

import fnmatch
import glob
import json
import os
import re
import signal
import sys
from pathlib import Path

SETTINGS = Path(__file__).resolve().parents[2] / "dotfiles/claude/settings.json"
# Both tools give the hook 10 seconds, then run the command.
TIME_LIMIT = 7

SHELLS = {"bash", "dash", "ksh", "sh", "zsh"}
INTERPRETERS = {"node", "perl", "python", "python3", "ruby"}
KEYWORDS = {"!", "do", "elif", "else", "if", "then", "until", "while", "{"}
WRAPPERS = {"builtin", "command", "env", "exec", "nice", "nohup", "time", "timeout"}
WRAPPERS |= {"xargs"}
ASSIGNMENT = re.compile(r"[A-Za-z_]\w*\+?=")
DURATION = re.compile(r"[\d.]+[smhd]?$")

ARITHMETIC = re.compile(r"\$\(\([^()]*(?:\([^()]*\)[^()]*)*\)\)")
VARIABLE = re.compile(r"\$\{\w+\}")
ANSI_STRING = re.compile(r"\$'([^'\\]*(?:\\.[^'\\]*)*)'", re.DOTALL)
REDIRECT = re.compile(r"<<<|<<-?|<>|<&|>&|&>>?|>>|>\||[<>](?!\()")
PLAIN = re.compile(r"[^\s;&|()<>'\"\\`$]+")
QUOTED = re.compile(r"[^\"\\`$]+")


class Denied(Exception):
    """A tool call that must not run."""


class Command:
    """One command of a script, without its quotes."""

    def __init__(self):
        self.words = []
        self.reads = []


class Parser:
    """Splits a shell script into its commands, including those in substitutions."""

    def __init__(self, text):
        self.text = text
        self.pos = 0
        self.commands = []
        self.code = []
        self.heredocs = []
        self.line_start = 0

    def parse(self, stop=""):
        """Reads commands up to an unquoted stop character, or to the end."""
        command = Command()
        word = None
        role = "word"
        quoted = False
        depth = 0
        while True:
            char = self.text[self.pos : self.pos + 1]
            if word is not None and (
                not char or char in " \t\r\n;&|()<>" or char == stop
            ):
                if role == "word":
                    command.words.append(word)
                elif role == "read":
                    command.reads.append(word)
                elif role.startswith("<<"):
                    self.heredocs.append((word, quoted, role == "<<-"))
                word, role, quoted = None, "word", False
            if not char and stop:
                raise Denied("This command has an unclosed quote or bracket")
            if not char or (char == stop and not depth):
                self.pos += 1
                self.finish(command)
                return
            if match := REDIRECT.match(self.text, self.pos):
                self.pos = match.end()
                operator = match[0]
                if operator in ("<<", "<<-"):
                    role = operator
                else:
                    role = "read" if operator in ("<", "<>") else "other"
            elif char in "\n;&|()":
                self.pos += 1
                depth += (char == "(") - (char == ")" and depth > 0)
                self.finish(command)
                command = Command()
                if char == "\n":
                    self.end_line()
            elif char in " \t\r<>":
                self.pos += 1
            elif char == "#" and word is None:
                end = self.text.find("\n", self.pos)
                self.pos = len(self.text) if end < 0 else end
            elif self.text.startswith("\\\n", self.pos):
                self.pos += 2
            else:
                quoted = quoted or char in "'\"\\"
                word = (word or "") + self.piece(char)

    def piece(self, char):
        """Reads the next part of a word."""
        if char == "'":
            end = self.text.find("'", self.pos + 1)
            if end < 0:
                raise Denied("This command has an unclosed quote")
            start, self.pos = self.pos + 1, end + 1
            return self.text[start:end]
        if char == '"':
            self.pos += 1
            return self.quoted_text('"')
        if char == "\\":
            self.pos += 2
            return self.text[self.pos - 1 : self.pos]
        if match := ANSI_STRING.match(self.text, self.pos):
            self.pos = match.end()
            return match[1].replace("\\", "")
        if char in "$`":
            return self.expansion(char)
        match = PLAIN.match(self.text, self.pos)
        self.pos = match.end() if match else self.pos + 1
        return match[0] if match else char

    def quoted_text(self, stop):
        """Reads double-quoted text, or an unquoted heredoc if stop is empty."""
        parts = []
        while True:
            char = self.text[self.pos : self.pos + 1]
            if char == stop:
                self.pos += 1
                return "".join(parts)
            if not char:
                raise Denied("This command has an unclosed quote")
            if char == "\\":
                parts.append(self.text[self.pos + 1 : self.pos + 2])
                self.pos += 2
            elif char in "$`":
                parts.append(self.expansion(char))
            else:
                match = QUOTED.match(self.text, self.pos)
                self.pos = match.end() if match else self.pos + 1
                parts.append(match[0] if match else char)

    def expansion(self, char):
        """Reads a substitution, whose commands count, or a variable as it is."""
        for pattern in (ARITHMETIC, VARIABLE):
            if match := pattern.match(self.text, self.pos):
                self.pos = match.end()
                return match[0]
        if char == "`" or self.text.startswith("$(", self.pos):
            self.pos += 1 if char == "`" else 2
            self.parse("`" if char == "`" else ")")
            return "$()"
        self.pos += 1
        return char

    def finish(self, command):
        if command.words or command.reads:
            self.commands.append(command)

    def end_line(self):
        """Reads the bodies of the heredocs that the line before opened."""
        line = self.commands[self.line_start :]
        heredocs, self.heredocs = self.heredocs, []
        for delimiter, quoted, indented in heredocs:
            tabs = r"\t*" if indented else ""
            end = re.compile(rf"^{tabs}{re.escape(delimiter)}$", re.MULTILINE)
            match = end.search(self.text, self.pos)
            if not match:
                raise Denied("This command has an unclosed heredoc")
            body = self.text[self.pos : match.start()]
            self.pos = match.end()
            readers = {name for command in line for name in stdin_readers(command)}
            if readers & SHELLS:
                self.include(body, Parser.parse)
            elif readers:
                self.code.append(body)
            elif not quoted:
                self.include(body, lambda parser: parser.quoted_text(""))
        self.line_start = len(self.commands)

    def include(self, text, read):
        parser = Parser(text)
        read(parser)
        self.commands += parser.commands
        self.code += parser.code


def command_name(word):
    return word.rsplit("/", 1)[-1]


def command_starts(words):
    """Returns each index in words that may hold the name of a command it runs."""
    starts = []
    i = 0
    while i < len(words):
        if words[i] in KEYWORDS or ASSIGNMENT.match(words[i]):
            i += 1
            continue
        starts.append(i)
        if command_name(words[i]) not in WRAPPERS:
            break
        i += 1
        # The word after a wrapper's option is either its value or the command.
        after_option = False
        while i < len(words):
            if words[i].startswith("-"):
                after_option = True
            elif ASSIGNMENT.match(words[i]) or DURATION.match(words[i]):
                after_option = False
            elif after_option:
                starts.append(i)
                after_option = False
            else:
                break
            i += 1
    for i, word in enumerate(words[:-1]):
        if word in ("-exec", "-execdir", "-ok"):
            starts.append(i + 1)
    return starts


def inline_code(arguments, flags):
    """Returns the code that follows an option such as -c or -lc, if any."""
    for i, word in enumerate(arguments[:-1]):
        if re.match(rf"-\w*[{flags}]$", word):
            return arguments[i + 1]
    return None


def stdin_readers(command):
    """Returns the shells and interpreters in a command that run their stdin."""
    for start in command_starts(command.words):
        name = command_name(command.words[start])
        arguments = command.words[start + 1 :]
        if name not in SHELLS | INTERPRETERS or inline_code(arguments, "ce"):
            continue
        # A first argument that is not an option is a script file, except after -o.
        options = [
            w for i, w in enumerate(arguments) if i == 0 or arguments[i - 1] != "-o"
        ]
        if "-s" in options or all(word.startswith("-") for word in options):
            yield name


def any_of(patterns):
    return re.compile("|".join(map(fnmatch.translate, patterns)) or r"(?!)")


class Guard:
    def __init__(self, deny, home, cwd):
        self.home = home
        # A `cd` can be inside a subshell, so paths are checked from every directory.
        self.directories = [cwd]
        commands, files = [], []
        for rule in deny:
            tool, _, pattern = rule[:-1].partition("(")
            if tool == "Bash":
                commands.append(pattern)
            elif tool == "Read" and pattern.startswith(("//", "~/")):
                path = pattern[1:] if pattern[0] == "/" else home + pattern[1:]
                path = path.replace("/**/", "*/").replace("**", "*")
                files.append(path)
                if path.endswith("/*"):
                    files.append(path[:-2])
        self.commands = any_of(commands)
        self.files = any_of(files)

    def check_script(self, text):
        parser = Parser(text)
        parser.parse()
        for command in parser.commands:
            self.check_command(command)
        for code in parser.code:
            self.check_code(code)

    def check_command(self, command):
        for word in command.reads:
            self.check_file(word)
        words = command.words
        starts = command_starts(words)
        for start in starts:
            name = command_name(words[start])
            arguments = words[start + 1 :]
            # The trailing space lets a pattern such as "sudo *" match a bare "sudo".
            text = " ".join([name, *arguments, ""])
            if self.commands.match(text):
                raise Denied(f"A deny rule blocks this command: {text[:200]}")
            if name in SHELLS and (code := inline_code(arguments, "c")):
                self.check_script(code)
            elif name in INTERPRETERS and (code := inline_code(arguments, "ce")):
                self.check_code(code)
            elif name == "eval":
                self.check_script(" ".join(arguments))
        if not starts or command_name(words[starts[0]]) in ("echo", "printf"):
            return
        for word in words[starts[0] :]:
            self.check_file(word)
            # Such as --env-file=.env, and curl's --data @.env.
            for value in (word.partition("=")[2], word.partition("@")[2]):
                if value:
                    self.check_file(value)
        if command_name(words[starts[0]]) in ("cd", "pushd"):
            target = next((w for w in words[starts[0] + 1 :] if w[:1] != "-"), "~")
            self.directories += [self.resolve(target, d) for d in self.directories]

    def check_code(self, code):
        """Checks the paths in code that is not a shell script."""
        for word in re.findall(r"[^\s'\"`(),;=\[\]{}<>]+", code):
            self.check_file(word)

    def resolve(self, word, directory):
        path = re.sub(r"^(~|\$HOME|\$\{HOME\})(?=/|$)", lambda _: self.home, word)
        path = re.sub(r"^\$(PWD|\{PWD\})(?=/|$)", lambda _: directory, path)
        path = os.path.normpath(os.path.join(directory, path))
        return path[1:] if path.startswith("//") else path

    def check_file(self, word):
        for directory in self.directories:
            path = self.resolve(word, directory)
            paths = [path]
            if glob.has_magic(path):
                paths += glob.iglob(path)
            for path in paths:
                if self.files.match(path):
                    raise Denied(f"A deny rule blocks reading {path[:200]}")


def decide(tool, call, deny, home):
    """Returns Antigravity's decision for a call, or raises Denied."""
    guard = Guard(deny, home, call["cwd"])
    if tool == "codex":
        guard.check_script(call["tool_input"]["command"])
        return {}
    arguments = call["toolCall"]["args"]
    if "Path" not in arguments:
        guard.check_script(arguments["CommandLine"])
        return {}
    guard.check_file(arguments["Path"])
    # Antigravity asks before each read outside the workspace, which these files are.
    path = guard.resolve(arguments["Path"], call["cwd"])
    if path.startswith((f"{home}/.agents/rules/", f"{home}/.agents/skills/")):
        return {"decision": "auto_approve"}
    return {}


def main():
    tool = sys.argv[1]
    # Ends this script with an error, which blocks the call.
    signal.alarm(TIME_LIMIT)
    deny = json.loads(SETTINGS.read_text())["permissions"]["deny"]
    try:
        decision = decide(tool, json.load(sys.stdin), deny, str(Path.home()))
    except Denied as error:
        reason = f"{error}. Do not work around this; ask the user."
        if tool == "codex":
            sys.exit(reason)
        decision = {"decision": "deny", "reason": reason}
    if tool == "agy":
        print(json.dumps(decision))


if __name__ == "__main__":
    main()
