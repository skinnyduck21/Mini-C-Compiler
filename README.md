# Mini C Compiler

A **lexer, parser, and intermediate code generator** for a subset of C, built using **Lex** and **Yacc**. This project performs lexical analysis, syntax parsing, semantic analysis (symbol table management), and generates **Three-Address Code (TAC)** as an intermediate representation.

---

## Features

- ✅ **Lexical Analysis**: Tokenizes input source code (keywords, operators, identifiers, literals)
- ✅ **Syntax Parsing**: Validates program structure using context-free grammar
- ✅ **Symbol Table**: Tracks variables, arrays, functions with scope management
- ✅ **Semantic Checks**: Variable declaration and usage validation
- ✅ **TAC Generation**: Produces three-address code for:
  - Arithmetic and logical operations
  - Control flow (if-else, while loops)
  - Array indexing
  - Function calls
  - Return and break statements

---

## Project Structure
```
Mini-C-Compiler/
├── lex.l              # Lexical analyzer specification
├── yacc.y             # Parser and grammar rules
├── symbol.h           # Symbol table and TAC declarations
├── symbol.c           # Symbol table and TAC implementation
├── Makefile           # Build automation
├── input1.txt         # Sample test input
├── test_cases/        # Additional test files
│   ├── input2a.txt
│   ├── input2b.txt
│   └── ...
└── README.md          # This file
```

---

## Prerequisites

This project uses traditional **lex** and **yacc** commands. On modern systems, these are typically provided by **flex** (Fast Lex) and **bison** (GNU Yacc).

### Installation
```bash
# macOS (Homebrew)
brew install flex bison

# Ubuntu/Debian
sudo apt-get install flex bison gcc

# Fedora/RHEL
sudo dnf install flex bison gcc
```

### macOS Setup (Important!)

macOS requires additional setup because the system's yacc is outdated:
```bash
# Install flex and bison
brew install flex bison

# Create symlinks for lex/yacc compatibility (if needed)
# Check if lex exists
which lex  # Should show /usr/bin/lex (built-in)

# Add Homebrew's bison to PATH (it provides yacc)
export PATH="/opt/homebrew/opt/bison/bin:$PATH"

# Make permanent by adding to ~/.zshrc
echo 'export PATH="/opt/homebrew/opt/bison/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# Verify installations
lex -V      # Should work (uses flex)
yacc --version  # Should show GNU Bison 3.8+
```

**Note:** On macOS, `lex` is typically available as `/usr/bin/lex` (which is actually flex), but `yacc` needs to come from Homebrew's bison.

### Linux Setup

On most Linux systems, `lex` and `yacc` are symlinks to `flex` and `bison`:
```bash
# Verify
ls -la /usr/bin/lex   # → /usr/bin/flex
ls -la /usr/bin/yacc  # → /usr/bin/bison

# If symlinks don't exist, create them
sudo ln -s /usr/bin/flex /usr/bin/lex
sudo ln -s /usr/bin/bison /usr/bin/yacc
```

---

## Building the Compiler

### 1. Compile the project
```bash
make
```

This generates:
- `y.tab.c` and `y.tab.h` (parser files from yacc.y using yacc)
- `lex.yy.c` (lexer file from lex.l using lex)
- `compiler` (executable)

**Build output:**
```
yacc -d yacc.y
lex lex.l
gcc -w -g lex.yy.c y.tab.c symbol.c -o compiler
```

### 2. Clean build artifacts
```bash
make clean
```

Removes all generated files: `lex.yy.c`, `y.tab.c`, `y.tab.h`, `compiler`, and object files.

---

## Running the Compiler

### Test with default input file
```bash
make test
```

Runs the compiler with `input1.txt` and displays:
- Parsing status
- Symbol table
- Generated three-address code

### Test all cases
```bash
make test_all
```

Runs the compiler on all files in the `test_cases/` directory.

### Run manually
```bash
./compiler < input1.txt
./compiler < test_cases/input2a.txt

# Or with file argument
./compiler input1.txt
```

---

## Sample Output

For this input:
```c
int x;
int main() {
    x = 5 + 3;
    return x;
}
```

**Output:**
```
Starting compilation...
Parsing completed successfully!

========== SYMBOL TABLE ==========
Name                 Type       Scope      IsArray    ArraySize 
----------------------------------------------------------
x                    int        0          No         0         
main                 int        0          No         0         
==================================

========== THREE-ADDRESS CODE ==========
  1: t0 = 5 + 3
  2: x = t0
  3: return x
==========================================
```

---

## Build System Details

The Makefile uses traditional Unix compiler tools:
- **`lex`**: Lexical analyzer generator (typically flex in compatibility mode)
- **`yacc -d`**: Parser generator with header file generation (typically bison with `-y` flag)
- **`gcc`**: C compiler with `-w` (suppress warnings) and `-g` (debug symbols)

### Build Process Flow
```
yacc.y  →  [yacc -d]  →  y.tab.c, y.tab.h
                              ↓
lex.l   →  [lex]      →  lex.yy.c (includes y.tab.h)
                              ↓
         [gcc]  ←  lex.yy.c + y.tab.c + symbol.c  →  compiler
```

### Makefile Variables

- `LEX = lex` - Lexical analyzer command
- `YACC = yacc` - Parser generator command
- `CC = gcc` - C compiler
- `CFLAGS = -w -g` - Compiler flags

You can override these during build:
```bash
make LEX=flex YACC=bison  # Explicitly use flex/bison
```

---

## Supported Language Features

### Data Types
- `int`, `double`, `bool`, `string`, `void`

### Operators
- **Arithmetic**: `+`, `-`, `*`, `/`, `%`
- **Relational**: `<`, `>`, `<=`, `>=`, `==`, `!=`
- **Logical**: `&&`, `||`, `!`
- **Assignment**: `=`

### Control Flow
- `if-else` statements
- `while` loops
- `return` and `break`

### Other Features
- Arrays: `int arr[10];`
- Function declarations with parameters
- Scoped variables (nested scopes)
- Function calls

---

## Example Test Cases

### Simple Arithmetic (`test_cases/input2a.txt`)
```c
int result;
int main() {
    result = 10 + 20 * 3;
    return result;
}
```

**Generated TAC:**
```
t0 = 20 * 3
t1 = 10 + t0
result = t1
return result
```

### If-Else Statement (`test_cases/input2b.txt`)
```c
int main() {
    int x;
    x = 15;
    if (x > 10) {
        x = x + 5;
    } else {
        x = x - 5;
    }
    return x;
}
```

**Generated TAC:**
```
x = 15
t0 = x > 10
if_false t0 goto L0
t1 = x + 5
x = t1
goto L1
L0:
t2 = x - 5
x = t2
L1:
return x
```

### While Loop (`test_cases/input2c.txt`)
```c
int main() {
    int i;
    int sum;
    i = 0;
    sum = 0;
    while (i < 10) {
        sum = sum + i;
        i = i + 1;
    }
    return sum;
}
```

**Generated TAC:**
```
i = 0
sum = 0
L0:
t0 = i < 10
if_false t0 goto L1
t1 = sum + i
sum = t1
t2 = i + 1
i = t2
goto L0
L1:
return sum
```

### Array Operations (`test_cases/input2d.txt`)
```c
int arr[5];
int main() {
    arr[0] = 10;
    arr[1] = arr[0] + 5;
    return arr[1];
}
```

**Generated TAC:**
```
arr[0] = 10
t0 = arr[0]
t1 = t0 + 5
arr[1] = t1
t2 = arr[1]
return t2
```

---

## Troubleshooting

### Common Errors and Solutions

| Error | Cause | Solution |
|-------|-------|----------|
| `lex: command not found` | lex not installed or not in PATH | Install flex, or create symlink |
| `yacc: command not found` | yacc not installed or not in PATH | Install bison and add to PATH |
| `y.tab.h: No such file` | Build artifacts from previous build | Run `make clean` then `make` |
| `xcode-select: error: tool 'yacc' requires Xcode` | Using macOS system yacc | Add Homebrew bison to PATH |
| `1 shift/reduce conflict` | Grammar ambiguity (dangling-else) | **Normal** - safe to ignore |

### macOS-Specific Issues

**Problem:** `yacc` requires Xcode
```
xcode-select: error: tool 'bison' requires Xcode, but active developer 
directory '/Library/Developer/CommandLineTools' is a command line tools instance
```

**Solution:**
```bash
# Install Homebrew's bison
brew install bison

# Add to PATH (priority over system tools)
export PATH="/opt/homebrew/opt/bison/bin:$PATH"

# Verify yacc now uses bison
which yacc          # Should show /opt/homebrew/opt/bison/bin/yacc
yacc --version      # Should show GNU Bison 3.8+

# Make permanent
echo 'export PATH="/opt/homebrew/opt/bison/bin:$PATH"' >> ~/.zshrc
```

### Linux-Specific Issues

**Problem:** `lex` or `yacc` not found

**Solution:**
```bash
# Install packages
sudo apt-get install flex bison

# Create symlinks if needed
sudo ln -sf /usr/bin/flex /usr/bin/lex
sudo ln -sf /usr/bin/bison /usr/bin/yacc
```

---

## Compiler Warnings

### Shift/Reduce Conflict

You may see this warning during compilation:
```
yacc.y: warning: 1 shift/reduce conflict [-Wconflicts-sr]
```

**Explanation:** This is **normal** and expected. It's caused by the dangling-else ambiguity:
```c
if (x) if (y) z = 1; else z = 2;
```

Should `else` bind to the first or second `if`? Yacc/Bison correctly resolves this by preferring shift (binding to the nearest `if`), which matches C language semantics.

**No action required** - the compiler handles this correctly.

---

## Technical Details

### Three-Address Code Format

The compiler generates TAC instructions in these formats:

| Operation | TAC Format | Example |
|-----------|------------|---------|
| Assignment | `result = arg1` | `x = t0` |
| Binary Op | `result = arg1 op arg2` | `t0 = a + b` |
| Unary Op | `result = op arg1` | `t1 = ! t0` |
| Array Read | `result = base[index]` | `t2 = arr[i]` |
| Array Write | `base[index] = value` | `arr[0] = 5` |
| Label | `label:` | `L1:` |
| Goto | `goto label` | `goto L2` |
| Conditional | `if_false cond goto label` | `if_false t0 goto L3` |
| Function Call | `result = call func` | `t3 = call foo` |
| Return | `return [value]` | `return x` |
| Break | `break` | `break` |

### Symbol Table

The symbol table tracks:
- Variable names and types
- Scope levels (for nested blocks)
- Array declarations with sizes
- Function declarations

### Temporary Variables

- Temporary variables are named `t0`, `t1`, `t2`, etc.
- Labels are named `L0`, `L1`, `L2`, etc.
- Both are generated sequentially during code generation

---

## Development Notes

### Extending the Compiler

To add new features:

1. **Add tokens** in `lex.l`
2. **Add grammar rules** in `yacc.y`
3. **Update symbol table** if needed in `symbol.c`
4. **Generate TAC** using `emitTAC()` function

### Code Structure

- **Lexer (`lex.l`)**: Pattern matching and token generation
- **Parser (`yacc.y`)**: Grammar rules and semantic actions
- **Symbol Table (`symbol.c/h`)**: Variable tracking and TAC generation
- **Main (`yacc.y`)**: Entry point and orchestration

---

## Author

**Keshav Mishra**  
Compiler Design Project - Resume Portfolio

---

## License

This project is for educational purposes.
