## stephenbaidu/tap

> Homebrew tap for tools by [@stephenbaidu](https://github.com/stephenbaidu).

## Usage

```bash
brew tap stephenbaidu/tap
```

Then install any formula:

```bash
brew install stephenbaidu/tap/<formula>
```

---

## Formulas

| Formula | Description | Repo |
| :--- | :--- | :--- |
| [colonsh](Formula/colonsh.rb) | A command-line alias manager and shell utility | [stephenbaidu/colonsh](https://github.com/stephenbaidu/colonsh) |

---

## Maintenance

### Updating a formula

```bash
make update-colonsh VERSION=v0.0.5
```

Or interactively (prompts for version):

```bash
make update-colonsh
```

The update script will:
1. Verify the tag exists on GitHub
2. Compute the SHA256 of the release tarball
3. Show a diff of the changes
4. Commit and push on confirmation
