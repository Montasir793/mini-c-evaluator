# Windows Build Fix Tasks

- [ ] Explain that `mingw32-make`, `build.bat`, and `run.bat` must be run from the correct extracted project folder or with the correct subfolder path.
- [ ] Export the AST `Node` type into the Bison-generated header so `lexer.l` can compile.
- [ ] Replace non-portable `strdup` usage with a Windows-safe helper and suppress avoidable lexer warnings.
- [ ] Rebuild the ZIP and provide the corrected PowerShell commands.
