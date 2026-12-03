# Ideas for Development of the Project
## GUI with SimplePYGUI
How the Architecture Works
- The Interface (PySimpleGUI): Captures user inputs (text fields, checkboxes, dropdowns).

- The Bridge (Python): Reads the event values, packages them, and executes the local typst compile command.

- The Engine (Typst CLI or Typst-PY): Receives the parameters via Typst's built-in --input flags and renders a polished PDF.
    - https://typst-py.readthedocs.io/en/latest/

## Nicer Typesetting
- https://typst.app/universe/package/droplet/

## Pull in data for Stem and Endings 
- https://github.com/jtauber/greek-inflexion
- https://github.com/morphgnt/sblgnt
- https://github.com/perseids-tools/morpheus
- https://github.com/Clear-Bible/macula-greek

- ADDONS_ZIP = "https://codeload.github.com/tonyjurg/N1904addons/zip/refs/heads/main"
- CORE_ZIP = "https://codeload.github.com/CenterBLC/N1904/zip/refs/heads/main"