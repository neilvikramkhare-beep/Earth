# Earth Programming Language

A custom, Python-like programming language.

## Installation

Earth runs on Python 3.9 or later. From the repository root, create and activate a virtual environment before installing.

**Windows PowerShell:**

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install .
earth --help
```

**macOS and Linux:**

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
earth --help
```

For an existing Python environment, `python -m pip install .` installs Earth into that environment. Optional integrations can be installed with `python -m pip install ".[web,data,security]"`; they are not required for the core runtime. If the `earth` command is not on PATH, activate the environment or run `python backend.py <command>`.

To install a per-user launcher and standard library from a working source checkout, first install the project and run `earth install`. On Windows this registers the current user's PATH and attempts to add Earth file associations without replacing an existing default. Windows may block association changes for protected extensions; in that case, run scripts with `earth <file>`. Open a new terminal afterward. The portable `backend.bat` launcher works from the checkout without installation.

The standalone `earth.exe` is a Windows x64 executable. Run `.\earth.exe install` to copy it and the bundled standard library into the current user's Earth runtime directory and add that directory to the user's PATH; open a new terminal afterward. On macOS and Linux (including Ubuntu), install the cross-platform Python package using the commands above instead. Earth does not bundle operating-system shells or third-party toolchains: `earth exec bash ...`, `earth exec pwsh ...`, `earth exec wsl ...`, and other `earth exec <program> ...` calls use programs already installed and available on that system's `PATH`.

### Usage

```text
earth <file.sl|file.et|file.eth>
earth run <file> [arguments...]
earth check <file>
earth install <package-name>
earth install ./local_earth_package
python earth_compiler.py <file.et>
earth compile <file>
earth transpile <file>
earth recommend [project-directory]
earth exec <program> [arguments...]
earth ide
earth ai status|explain|generate|fix|complete
earth epip list
```

`earth install <package-name>` installs the Python backend for an Earth facade into the active Python environment (`earth install numpy`, `earth install matplotlib`, or `earth install web`). The `web`, `data`, and `security` names install the matching optional backend groups; bundled standard-library modules such as `json` need no installation. Other package names are passed to `python -m pip install`. Local Earth source modules or directories can be installed with the same command; `earth epip install` remains available for explicit local-library management. JavaScript, Java, Rust, and other native toolchains still use their ecosystem package managers through `earth exec`.

The `.sl`, `.et`, and `.eth` extensions are supported; `.eh` remains available for compatibility.

`earth ide` opens the built-in Earth editor. It includes Earth syntax highlighting, block indentation, syntax checking, file handling, and script execution. Running an unsaved buffer sends its source directly to the runtime; it does not create a shared temporary source file.

The workspace recommends the Earth Language Support VS Code extension. The packaged extension registers `.sl`, `.et`, `.eh`, and `.eth` and declares compatibility with VS Code `^1.60.0`; installing it in other VS Code profiles or installations remains a per-installation action.

### Earth modules and packages

Earth scripts can import `.sl`, `.et`, `.eh`, and `.eth` modules from the script's project directory, the project's `SL_Packages` folder, or the installed Earth `SL_Packages` library. Project roots are discovered from `earth_config.json`, common language manifests, or a conventional `src/` layout, so a script can be launched by absolute path from outside its project. Package directories can use an `__init__.et` file; namespace-style directories without one are also supported.
Bundled modules represented by dotted filenames, such as `Crypto.Cipher.AES.sl`, also support standard nested imports such as `from Crypto.Cipher.AES import init`.

```text
my-project/
  main.et
  helpers.et
  my_package/
    __init__.et
    tools.et
  SL_Packages/
    project_utils.sl
```

Earth accepts optional trailing semicolons on statements, including statements inside functions and control-flow blocks. Use `#` for comments. Full-line `//` comments remain supported for older source, while `//` inside expressions is preserved as floor division. The backend transpiles Earth source before Python parses or executes it, keeping Earth statement syntax separate from Python's syntax rules.

Use standard import forms such as `import helpers`, `import helpers;`, `from my_package.tools import answer`, and `import project_utils`. Native Python modules remain importable; missing imports and runtime errors are reported rather than silently ignored.

Earth projects can use a Python-style `src/` layout. A generated project places the package under `src/<package>/`, keeps `__init__.et` beside package modules, and starts from `src/main.et`:

```text
my-project/
  earth_config.json
  src/
    main.et
    my_project/
      __init__.et
      core.et
  tests/
  public/
```

Create this structure with `earth epip init my-project`. Earth resolves built-in `SL_Packages` modules, project modules, `src/` modules, namespace packages, and per-user packages from the Earth package directory. Install a local module or package directory with `earth epip install helpers.et` or `earth epip install ./my_project`.

### Handling errors

Earth supports Python-style `try`/`except` blocks. Catch an error around the function or section that may fail so later work can continue:

```text
define load_data():
    raise ValueError("input is invalid")

try:
    load_data()
except ValueError as error:
    print("Could not load data:", error)

print("The rest of the program can continue")
```

Errors not caught by a matching `except` still stop the current script and are reported. This keeps failures visible instead of silently ignoring them.

### Algorithm examples

```text
text = "earth language"
frequencies = {}
for symbol in text:
    frequencies[symbol] = frequencies.get(symbol, 0) + 1
model = huffmanBuild(frequencies)
bits = huffmanEncode(text, model)
original = huffmanDecode(bits, model)
flow = earthAlgoEdmondsKarpMaxFlow(capacities, "source", "sink")
components = earthAlgoTarjanScc(directed_graph)
```

The new graph algorithms and fourth-order Runge-Kutta implementation live in `script.et`. Huffman coding, Naive Bayes, Simpson integration, interval scheduling, and K-nearest-neighbor classification already existed and are reused rather than duplicated. Run `earth script.et` to execute its algorithm demonstration suite.

### Local AI coding assistance

Earth provides local-model assistance through Ollama. Install Ollama separately, start it, and download a coding model:

```text
ollama pull qwen2.5-coder:7b
earth ai status
earth ai explain main.et
earth ai fix main.et
earth ai generate "write a function that validates an email address"
```

Set `EARTH_AI_MODEL` to use a different model already installed in Ollama. Earth sends prompts only to a loopback Ollama endpoint (`localhost` or `127.0.0.1`, default `http://127.0.0.1:11434`) and rejects non-local endpoint URLs. AI-generated changes are suggestions; the CLI does not modify source files.

Earth scripts can call the same local assistant API:

```text
status = earthAIStatus()
suggestion = earthAIAssist("explain", sourceCode)
```

The VS Code extension source in [`vscode-extension/`](./vscode-extension/) provides syntax highlighting, snippets, current-file completions and symbols, hover, signature help, go-to-definition, and compiler-backed syntax diagnostics. **Earth: Run Script** executes the saved file; **Earth: Check Syntax** compiles the current buffer without running it. The extension also offers local AI explanations, generation, fixes, and completion; suggestions require confirmation before they change source. Set `earth.executable` if the CLI is not on PATH. Package it with `npx @vscode/vsce package` from the extension directory and install the generated VSIX. The workspace cannot install extensions into every VS Code profile automatically. Remote AI providers are not enabled.

### Mixed-language projects

`earth recommend [project-directory]` scans a project for common language source files and manifests, checks for matching toolchains on `PATH`, and reports setup recommendations. The scan skips generated and dependency directories such as `.git`, `node_modules`, `build`, and virtual environments.

Earth programs can invoke installed language tools using argument arrays (not shell strings), or exchange JSON over standard input/output:

```text
result = earthRunExternal(["node", "worker.js"], cwd=".")
reply = earthCallExternalJSON(["python", "worker.py"], {"action": "analyze"})
```

For `earthCallExternalJSON`, the worker reads one JSON value from stdin and writes one JSON value to stdout; a non-zero process exit or invalid JSON is reported as an error. Use `earth exec <program> [arguments...]` to run a native toolchain from the command line. Earth does not install compilers or translate every language; each project's native runtime/build tools must be installed and available on `PATH`. The language catalog can be extended as additional toolchains are needed.

Non-Earth projects can access bundled Earth standard-library modules through the same process interface:

```text
earth modules list
earth modules call --json-stdin
```

Send one JSON request to stdin, for example `{"module":"json","function":"loads","args":["{\"answer\":42}"]}`. The command writes one JSON response containing `ok`, `result` or a structured `error`, plus any captured module `stdout` and `stderr`; its exit code is zero on success and non-zero on failure. Any host language that can start a process and pipe stdin/stdout—including Python, Java, JavaScript, C#, Go, Ruby, PHP, Haskell, Prolog, C++, PowerShell, and Batch—can use this contract without a language-specific port. Calls target public callable members and use JSON-compatible arguments and return values. Modules that wrap optional third-party Python packages still require those dependencies in the Earth runtime environment.

## 🏛️ One Language, One File Architecture

To maintain a clean, maintainable, and unified codebase, all subsystems and future additions follow the **One Language, One File** standard:

- **Python**: [`backend.py`](file:///c:/Users/Admin/Desktop/Earth/backend.py)
- **Earth Language (.sl)**: [`backend.sl`](file:///c:/Users/Admin/Desktop/Earth/backend.sl)
- **Earth Language (.et)**: [`backend.et`](file:///c:/Users/Admin/Desktop/Earth/backend.et)
- **Windows Batch**: [`backend.bat`](file:///c:/Users/Admin/Desktop/Earth/backend.bat)
- **PowerShell**: [`backend.ps1`](file:///c:/Users/Admin/Desktop/Earth/backend.ps1)
- **Web UI & Dashboard**: [`backend.html`](file:///c:/Users/Admin/Desktop/Earth/backend.html)
- **C#**: [`backend.cs`](file:///c:/Users/Admin/Desktop/Earth/backend.cs)
- **Java**: [`backend.java`](file:///c:/Users/Admin/Desktop/Earth/backend.java)
- **Go**: [`backend.go`](file:///c:/Users/Admin/Desktop/Earth/backend.go)
- **Ruby**: [`backend.rb`](file:///c:/Users/Admin/Desktop/Earth/backend.rb)
- **PHP**: [`backend.php`](file:///c:/Users/Admin/Desktop/Earth/backend.php)
- **Haskell**: [`backend.hs`](file:///c:/Users/Admin/Desktop/Earth/backend.hs)
- **Prolog**: [`backend.pl`](file:///c:/Users/Admin/Desktop/Earth/backend.pl)
- **JavaScript**: [`backend.js`](file:///c:/Users/Admin/Desktop/Earth/backend.js)
- **C++**: [`backend.cpp`](file:///c:/Users/Admin/Desktop/Earth/backend.cpp)

All future updates and features across any language must be added directly into that language's single dedicated backend file.
