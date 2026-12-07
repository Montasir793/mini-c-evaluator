# Mini-C Evaluator — Minimal Local Version

This is the simple version for a compiler-design lab submission. It has only four parts: `compiler/` for Flex/Bison/C, `server.py` for the local Python server, `frontend/index.html` for the browser interface, and `run.bat` for starting it.

## One-time setup

Install `gcc`, `flex`, `bison`, and Python, and make sure they are available in the VS Code terminal.

Open this folder in VS Code and build the compiler:

```powershell
cd compiler
.\build.bat
cd ..
```

## Run

From the project root:

```powershell
python server.py
```

Open [http://localhost:8000](http://localhost:8000). You can also double-click `run.bat` after the first setup.

## Float example

```c
float price = 12.5;
float tax = 1.5;
print(price + tax);
```

Output:

```text
14
```

The evaluator supports `int`, `float`, decimal numbers, arithmetic, comparisons, `if/else`, `while`, `print`, and syntax/runtime errors.

## Optional Makefile build

From `compiler/`, use GNU Make in Git Bash or MSYS2:

```bash
make
make test
```

The Windows batch file is simpler if you are using PowerShell.


## Important Windows folder note

The Makefile and `build.bat` are inside the `compiler` folder. If your terminal prompt ends with:

```text
...\mini-c-evaluator-simple\mini-c-evaluator-simple>
```

then first run:

```powershell
cd compiler
```

To build with the batch file:

```powershell
.\build.bat
cd ..
python server.py
```

To build with MinGW Make:

```powershell
mingw32-make -C compiler
mingw32-make -C compiler test
```

Do not run `mingw32-make` from the project root unless you add a root Makefile. The current Makefile is located at `compiler\Makefile`.

The easiest complete command from the project root is:

```powershell
.\run.bat
```

`run.bat` automatically changes into `compiler`, builds `mini_c.exe` if it is missing, returns to the project root, and starts `server.py`.
